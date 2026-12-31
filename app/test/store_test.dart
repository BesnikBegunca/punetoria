import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:megatools/models.dart';
import 'package:megatools/send.dart';
import 'package:megatools/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final text = File('assets/katalogu.json').readAsStringSync();

  Future<Store> fresh() async {
    SharedPreferences.setMockInitialValues({});
    return Store(await SharedPreferences.getInstance(), Store.parseCatalog(text)!);
  }

  test('katalogu është i plotë: çdo vegël ka kategori dhe vizatim', () {
    final c = Store.parseCatalog(text)!;
    final ids = {for (final x in c.categories) x.id};
    expect({for (final p in c.products) p.id}.length, c.products.length);
    for (final p in c.products) {
      expect(ids, contains(p.category), reason: p.id);
      expect(p.cents, greaterThan(0));
      if (!p.image.startsWith('https://')) {
        expect(File('assets/vegla/${p.image}.svg').existsSync(), isTrue, reason: p.id);
      }
    }
  });

  test('katalogu i prishur nuk e rrëzon aplikacionin', () {
    expect(Store.parseCatalog('{'), isNull);
    expect(Store.parseCatalog('{"shop":{},"categories":[],"products":[]}'), isNull);
  });

  test('totalet dhe dërgesa', () async {
    final s = await fresh();
    s.add('trapan');
    s.add('doreza', 2);
    expect(s.subtotal, s.catalog.byId('trapan')!.cents + 2 * s.catalog.byId('doreza')!.cents);
    expect(s.items, 3);
    expect(s.fee(pickup: true), 0);
    expect(euro(9470), '94,70 €');
    expect(euro(5), '0,05 €');
  });

  test('numri dhe njësia nuk ndahen', () {
    expect(keepUnits('Trapan me bateri 18 V'), 'Trapan me bateri 18\u00A0V');
    expect(keepUnits('Sharrë rrethore 190 mm'), 'Sharrë rrethore 190\u00A0mm');
  });

  test('zbritja dhe renditja', () {
    Product p(Object? old) => Product.fromJson({'id': 'a', 'category': 'el', 'name': 'A', 'price': 80, 'oldPrice': old});
    expect(p(100).discount, 20);
    expect(p(80).discount, isNull);
    expect(p(null).discount, isNull);
    final cents = [for (final x in Store.parseCatalog(text)!.search('', null, SortBy.cheap)) x.cents];
    expect(cents, [...cents]..sort());
  });

  test('kërkimi pa ë dhe ç', () {
    final c = Store.parseCatalog(text)!;
    expect(c.search('CEKIC', null).single.id, 'cekic');
    expect(c.search('', 'mb').every((p) => p.category == 'mb'), isTrue);
  });

  test('porosia ruhet, zbraz shportën dhe fshihet', () async {
    final s = await fresh();
    s.add('dana', 2);
    final o = s.draft(name: ' Arta Test ', phone: '044 000 000', address: 'Ferizaj, Rruga 1', pickup: false);
    s.place(o);
    expect(s.items, 0);
    final again = Store(await SharedPreferences.getInstance(), s.catalog);
    expect(again.orders.single.total, o.total);
    expect(again.buyerName, 'Arta Test');
    await again.forgetMe();
    expect(again.buyerPhone, '');
    expect(Store(await SharedPreferences.getInstance(), s.catalog).orders, isEmpty);
  });

  test('mesazhi i porosisë', () async {
    final s = await fresh();
    s.add('dana');
    const shop = Shop(phone: '+383 44 000 000', feeCents: 200, deliveryNote: '', pickupAddress: '');
    final o = s.draft(name: 'Arta Test', phone: '044000000', address: 'Ferizaj', pickup: true);
    expect(o.message, startsWith('Porosi nga MegaTools'));
    expect(o.message, contains('E marr vetë në dyqan'));
    expect(o.message, isNot(contains('Dërgesa')));
    final wa = orderUri(Channel.whatsapp, shop, o);
    expect(wa.path, '/38344000000');
    expect(wa.queryParameters['text'], o.message);
    expect(orderUri(Channel.sms, shop, o).toString(), startsWith('sms:+38344000000&body='));
  });
}
