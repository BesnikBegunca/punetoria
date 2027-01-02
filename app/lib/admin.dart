import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'models.dart';
import 'store.dart';

typedef Json = Map<String, dynamic>;

/// (metoda, rruga, trupi, çelësi) → (statusi, përgjigjja)
typedef Transport = Future<(int, String)> Function(String method, String path, Json? body, String token);

class AdminError implements Exception {
  const AdminError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Ana e dyqanit: e ndryshon katalogun dhe i ngarkon fotot në repon e GitHub-it.
/// Çelësi ruhet vetëm në Keychain të këtij telefoni.
class Admin extends ChangeNotifier {
  Admin(this.store);

  final Store store;
  Transport transport = _gitHub;

  static const repos = ['BesnikBegunca/megatools', 'BesnikBegunca/punetoria'];
  static const catalogPath = 'app/assets/katalogu.json';
  static const _storage = FlutterSecureStorage();

  String? _token;
  String? _repo;

  /// Katalogu i plotë, edhe me produktet e fshehura.
  Json? json;

  bool get signedIn => _token != null && _repo != null;

  List<Json> list(String key) => [for (final x in (json?[key] as List? ?? const [])) x as Json];
  List<Json> get products => list('products');
  List<Json> get categories => list('categories');

  Future<void> restore() async {
    try {
      final token = await _storage.read(key: 'admin.token');
      final repo = await _storage.read(key: 'admin.repo');
      if (token == null || repo == null) return;
      _token = token;
      _repo = repo;
      notifyListeners();
    } catch (e) {
      debugPrint('Keychain nuk u lexua: $e');
    }
  }

  Future<void> signIn(String token) async {
    final t = token.trim();
    for (final repo in repos) {
      final (status, body) = await _send('GET', '/repos/$repo', null, t);
      if (status == 404) continue;
      if (status != 200) throw _error(status);
      final name = (jsonDecode(body) as Json)['full_name'] as String;
      // Repoja është publike, prandaj leximi nuk provon asgjë. Ky "blob" nuk del
      // askund, por pranohet vetëm kur çelësi ka leje të shkruajë.
      final (write, _) =
          await _send('POST', '/repos/$name/git/blobs', {'content': 'MegaTools', 'encoding': 'utf-8'}, t);
      if (write != 201) throw _error(write);
      _token = t;
      _repo = name;
      await load();
      try {
        await _storage.write(key: 'admin.token', value: t);
        await _storage.write(key: 'admin.repo', value: name);
      } catch (e) {
        debugPrint('Keychain nuk u shkrua: $e');
      }
      return;
    }
    throw const AdminError('Ky çelës nuk e sheh repon e dyqanit.');
  }

  Future<void> signOut() async {
    _token = _repo = null;
    json = null;
    notifyListeners();
    store.goTo(store.tab); // heq ikonën e panelit te Kreu
    try {
      await _storage.delete(key: 'admin.token');
      await _storage.delete(key: 'admin.repo');
    } catch (e) {
      debugPrint('Keychain nuk u pastrua: $e');
    }
  }

  Future<void> load() async {
    final (text, _) = await _read();
    await _adopt(text);
  }

  /// Merr versionin e fundit, e ndryshon dhe e ruan. Nëse dikush tjetër ruajti
  /// ndërkohë, provon prapë mbi versionin e ri.
  Future<void> save(String message, void Function(Json catalog) change) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final (text, sha) = await _read();
      final next = jsonDecode(text) as Json;
      change(next);
      final out = '${const JsonEncoder.withIndent('  ').convert(next)}\n';
      if (Store.parseCatalog(out) == null) {
        throw const AdminError('Duhet të mbetet së paku një produkt i dukshëm në dyqan.');
      }
      final (status, _) = await _send('PUT', '/repos/$_repo/contents/$catalogPath', {
        'message': message,
        'content': base64Encode(utf8.encode(out)),
        'sha': sha,
        'branch': 'main',
      });
      if (status == 200 || status == 201) return _adopt(out);
      if (status != 409) throw _error(status);
    }
    throw const AdminError('Katalogu po ndryshohet nga dikush tjetër. Provo prapë.');
  }

  /// Kthen adresën publike të fotos. Fotot e vjetra nuk fshihen, sepse i
  /// përdorin porositë e mëparshme te blerësit.
  Future<String> uploadPhoto(Uint8List jpg, String productId) async {
    final path = 'fotot/$productId-${DateTime.now().millisecondsSinceEpoch}.jpg';
    final (status, _) = await _send('PUT', '/repos/$_repo/contents/$path',
        {'message': 'Foto: $productId', 'content': base64Encode(jpg), 'branch': 'main'});
    if (status != 201) throw _error(status);
    return 'https://raw.githubusercontent.com/$_repo/main/$path';
  }

  Future<(String, String)> _read() async {
    final (status, body) = await _send('GET', '/repos/$_repo/contents/$catalogPath?ref=main', null);
    if (status != 200) throw _error(status);
    final j = jsonDecode(body) as Json;
    final bytes = base64Decode((j['content'] as String).replaceAll(RegExp(r'\s'), ''));
    return (utf8.decode(bytes), j['sha'] as String);
  }

  Future<void> _adopt(String text) async {
    json = jsonDecode(text) as Json;
    await store.adoptCatalog(text);
    notifyListeners();
  }

  Future<(int, String)> _send(String method, String path, Json? body, [String? token]) async {
    try {
      return await transport(method, path, body, token ?? _token!);
    } on AdminError {
      rethrow;
    } catch (e) {
      debugPrint('GitHub: $e');
      throw const AdminError('Nuk u lidh. Kontrollo internetin dhe provo prapë.');
    }
  }

  static AdminError _error(int status) => AdminError(switch (status) {
        401 => 'Çelësi nuk vlen ose i ka kaluar afati. Krijo një të ri dhe hyr prapë.',
        403 || 404 => 'Çelësi nuk ka leje të ruajë. Duhet Contents: Read and write për repon e dyqanit.',
        429 => 'Shumë ndryshime njëherësh. Prit një minutë dhe provo prapë.',
        _ => 'GitHub nuk e pranoi ndryshimin ($status). Provo prapë.',
      });

  static Future<(int, String)> _gitHub(String method, String path, Json? body, String token) async {
    const limit = Duration(seconds: 60);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final req = await client.openUrl(method, Uri.parse('https://api.github.com$path'));
      req.headers
        ..set('Authorization', 'Bearer $token')
        ..set('Accept', 'application/vnd.github+json')
        ..set('X-GitHub-Api-Version', '2022-11-28')
        ..set('User-Agent', 'MegaTools');
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(jsonEncode(body)));
      }
      final res = await req.close().timeout(limit);
      return (res.statusCode, await res.transform(utf8.decoder).join().timeout(limit));
    } finally {
      client.close(force: true);
    }
  }
}

/// "79,90" ose "79.9" → 7990; null kur nuk është çmim.
int? parseCents(String text) {
  final t = text.replaceAll('€', '').trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,6}(\.\d{1,2})?$').hasMatch(t)) return null;
  return (double.parse(t) * 100).round();
}

String centsInput(int cents) => euro(cents).replaceAll(' €', '');

/// Blerësi paguan `price`; `oldPrice` është çmimi i rregullt kur ka zbritje.
void setPrice(Json product, int regular, int? discounted) {
  product['price'] = (discounted ?? regular) / 100;
  if (discounted == null) {
    product.remove('oldPrice');
  } else {
    product['oldPrice'] = regular / 100;
  }
}

/// Zbritja në përqindje, e rrumbullakuar në 10 cent.
int discounted(int regular, int percent) => (regular * (100 - percent) / 1000).round() * 10;

String newId(String name, Iterable<String> taken) {
  final base = plain(name).replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  final start = base.isEmpty ? 'produkt' : base;
  var id = start;
  for (var i = 2; taken.contains(id); i++) {
    id = '$start-$i';
  }
  return id;
}

/// 044 123 456 → +38344123456
String normalPhone(String text) {
  var t = text.replaceAll(RegExp(r'[^\d+]'), '');
  if (t.startsWith('00')) t = '+${t.substring(2)}';
  if (t.startsWith('0')) t = '+383${t.substring(1)}';
  if (t.startsWith('383')) t = '+$t';
  return t;
}
