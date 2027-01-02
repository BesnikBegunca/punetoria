import 'dart:convert';

import 'package:megatools/admin.dart';

/// GitHub i rremë për teste: ruan katalogun në memorie dhe nuk prek repon.
class FakeGitHub {
  FakeGitHub(this.catalog);

  String catalog;
  int version = 1;
  int conflicts = 0;
  bool canWrite = true;
  final List<String> messages = [];
  final List<String> photos = [];

  Json get json => jsonDecode(catalog) as Json;

  Future<(int, String)> call(String method, String path, Json? body, String token) async {
    if (token == 'gabim') return (401, '{}');
    if (method == 'GET' && path == '/repos/BesnikBegunca/megatools') return (404, '{}');
    if (method == 'GET' && path == '/repos/BesnikBegunca/punetoria') {
      return (200, '{"full_name":"BesnikBegunca/punetoria"}');
    }
    if (method == 'GET') {
      return (200, jsonEncode({'content': base64Encode(utf8.encode(catalog)), 'sha': '$version'}));
    }
    if (!canWrite) return (403, '{}');
    if (method == 'POST') return (201, '{}');
    if (path.contains('/fotot/')) {
      photos.add(path);
      return (201, '{}');
    }
    if (conflicts > 0) {
      conflicts--;
      version++;
      return (409, '{}');
    }
    if (body!['sha'] != '$version') return (409, '{}');
    version++;
    messages.add(body['message'] as String);
    catalog = utf8.decode(base64Decode(body['content'] as String));
    return (200, '{}');
  }
}
