import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'admin.dart';
import 'models.dart';

/// Ndryshimet në këtë skedar të repos (çmime, vegla, numri i dyqanit) dalin në
/// aplikacion pa version të ri.
/// Adresa e dytë është emri i vjetër i repos.
const catalogUrls = [
  'https://raw.githubusercontent.com/BesnikBegunca/megatools/main/app/assets/katalogu.json',
  'https://raw.githubusercontent.com/BesnikBegunca/punetoria/main/app/assets/katalogu.json',
];

class Store extends ChangeNotifier {
  Store(this._prefs, this.catalog) {
    _load();
  }

  final SharedPreferences _prefs;
  Catalog catalog;
  late final Admin admin = Admin(this);

  final Map<String, int> _cart = {};
  final List<Order> orders = [];
  final Set<String> _favorites = {};

  int tab = 0;
  String query = '';
  String? category;
  SortBy sort = SortBy.shop;

  /// Hap tastierën kur kërkimi preket te Kreu.
  bool focusSearch = false;

  static Future<Store> open() async {
    final prefs = await SharedPreferences.getInstance();
    Catalog? catalog;
    final saved = prefs.getString('catalog');
    if (saved != null) catalog = parseCatalog(saved);
    catalog ??= parseCatalog(await rootBundle.loadString('assets/katalogu.json'))!;
    return Store(prefs, catalog);
  }

  /// Kthen null kur skedari është i prishur, që aplikacioni të mos ndalet.
  static Catalog? parseCatalog(String text) {
    try {
      return Catalog.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshCatalog() async {
    // Admini lexon drejt nga GitHub; adresa publike vonohet disa minuta.
    if (admin.signedIn) {
      try {
        return await admin.load();
      } catch (e) {
        debugPrint('Admini nuk u rifreskua: $e');
      }
    }
    for (final url in catalogUrls) {
      final text = await _download(url);
      if (text != null && await adoptCatalog(text)) return;
    }
  }

  Future<bool> adoptCatalog(String text) async {
    final fresh = parseCatalog(text);
    if (fresh == null) return false;
    catalog = fresh;
    _cart.removeWhere((id, _) => fresh.byId(id) == null);
    if (category != null && !fresh.categories.any((c) => c.id == category)) category = null;
    await _prefs.setString('catalog', text);
    notifyListeners();
    return true;
  }

  static Future<String?> _download(String url) async {
    const limit = Duration(seconds: 12);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final res = await (await client.getUrl(Uri.parse(url))).close().timeout(limit);
      if (res.statusCode != 200) return null;
      return await res.transform(utf8.decoder).join().timeout(limit);
    } catch (e) {
      debugPrint('Katalogu nuk u rifreskua: $e'); // pa internet mbetet ai i ruajturi
      return null;
    } finally {
      client.close(force: true);
    }
  }

  void _load() {
    _favorites.addAll(_prefs.getStringList('favorites') ?? const []);
    try {
      final cart = jsonDecode(_prefs.getString('cart') ?? '{}') as Map<String, dynamic>;
      cart.forEach((id, n) {
        if (n is int && n > 0 && catalog.byId(id) != null) _cart[id] = n;
      });
      for (final o in jsonDecode(_prefs.getString('orders') ?? '[]') as List) {
        orders.add(Order.fromJson(o as Map<String, dynamic>));
      }
    } catch (e) {
      debugPrint('Të dhënat e ruajtura nuk u lexuan: $e');
    }
  }

  // Shporta
  int count(String id) => _cart[id] ?? 0;
  int get items => _cart.values.fold(0, (a, b) => a + b);
  List<Product> get cartProducts => [
        for (final p in catalog.products)
          if (count(p.id) > 0) p,
      ];
  int get subtotal => cartProducts.fold(0, (a, p) => a + p.cents * count(p.id));
  int fee({required bool pickup}) => pickup ? 0 : catalog.shop.feeCents;

  void setCount(String id, int n) {
    if (n > 0) {
      _cart[id] = n > 99 ? 99 : n;
    } else {
      _cart.remove(id);
    }
    _prefs.setString('cart', jsonEncode(_cart));
    notifyListeners();
  }

  void add(String id, [int n = 1]) => setCount(id, count(id) + n);

  // Lëvizja
  void goTo(int t) {
    tab = t;
    notifyListeners();
  }

  void openTools({String? category, bool search = false}) {
    focusSearch = search;
    this.category = category;
    query = '';
    goTo(1);
  }

  void search(String text) {
    query = text;
    notifyListeners();
  }

  void sortBy(SortBy s) {
    sort = s;
    notifyListeners();
  }

  // Të preferuarat
  bool isFavorite(String id) => _favorites.contains(id);
  List<Product> get favorites => [
        for (final p in catalog.products)
          if (isFavorite(p.id)) p,
      ];

  void toggleFavorite(String id) {
    if (!_favorites.remove(id)) _favorites.add(id);
    _prefs.setStringList('favorites', _favorites.toList());
    notifyListeners();
  }

  void pickCategory(String? id) {
    category = id;
    notifyListeners();
  }

  // Blerësi (mbetet vetëm në telefon)
  String get buyerName => _prefs.getString('buyer.name') ?? '';
  String get buyerPhone => _prefs.getString('buyer.phone') ?? '';
  String get buyerAddress => _prefs.getString('buyer.address') ?? '';

  Order draft({required String name, required String phone, required String address, required bool pickup}) => Order(
        date: DateTime.now(),
        lines: [for (final p in cartProducts) OrderLine(p.name, p.image, p.cents, count(p.id))],
        feeCents: fee(pickup: pickup),
        pickup: pickup,
        name: name.trim(),
        phone: phone.trim(),
        address: address.trim(),
      );

  void place(Order o) {
    orders.insert(0, o);
    _cart.clear();
    _prefs.setString('cart', '{}');
    _prefs.setString('orders', jsonEncode([for (final x in orders) x.toJson()]));
    _prefs.setString('buyer.name', o.name);
    _prefs.setString('buyer.phone', o.phone);
    if (!o.pickup) _prefs.setString('buyer.address', o.address);
    goTo(3);
  }

  Future<void> forgetMe() async {
    orders.clear();
    for (final k in ['orders', 'buyer.name', 'buyer.phone', 'buyer.address']) {
      await _prefs.remove(k);
    }
    notifyListeners();
  }
}
