import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:megatools/admin.dart';
import 'package:megatools/main.dart';
import 'package:megatools/models.dart';
import 'package:megatools/photo.dart';
import 'package:megatools/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../integration_test/fake_github.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final text = File('assets/katalogu.json').readAsStringSync();

  setUpAll(() async {
    final font = FontLoader('Archivo')
      ..addFont(File('assets/fonts/Archivo.ttf').readAsBytes().then((b) => ByteData.sublistView(b)));
    await font.load();
  });

  Future<(Store, FakeGitHub)> start({bool signIn = true}) async {
    SharedPreferences.setMockInitialValues({});
    final s = Store(await SharedPreferences.getInstance(), Store.parseCatalog(text)!);
    final hub = FakeGitHub(text);
    s.admin.transport = hub.call;
    if (signIn) await s.admin.signIn('ok');
    return (s, hub);
  }

  test('çmimet: leximi, zbritja dhe rrumbullakimi', () {
    expect(parseCents('79,90'), 7990);
    expect(parseCents('79.9 €'), 7990);
    expect(parseCents('5'), 500);
    expect(parseCents('-5'), isNull);
    expect(parseCents('1,234'), isNull);
    expect(parseCents(''), isNull);
    expect(discounted(7990, 20), 6390);
    final p = <String, dynamic>{};
    setPrice(p, 7990, 5990);
    expect(p, {'price': 59.9, 'oldPrice': 79.9});
    setPrice(p, 7990, null);
    expect(p, {'price': 79.9});
  });

  test('numri dhe id-të', () {
    expect(normalPhone('044 123 456'), '+38344123456');
    expect(normalPhone('+383 44/123-456'), '+38344123456');
    expect(normalPhone('0038344123456'), '+38344123456');
    expect(newId('Çekiç 500 g', []), 'cekic-500-g');
    expect(newId('Çekiç', ['cekic', 'cekic-2']), 'cekic-3');
  });

  test('hyrja: çelës i gabuar dhe çelës pa leje', () async {
    final (s, hub) = await start(signIn: false);
    await expectLater(s.admin.signIn('gabim'), throwsA(isA<AdminError>()));
    hub.canWrite = false;
    await expectLater(s.admin.signIn('ok'), throwsA(isA<AdminError>()));
    expect(s.admin.signedIn, isFalse);
  });

  test('ruajtja e mbijeton konfliktin dhe i ruan fushat tjera', () async {
    final (s, hub) = await start();
    hub.conflicts = 1;
    await s.admin.save('x', (c) => setPrice((c['products'] as List).first as Json, 10000, 7500));
    expect(s.catalog.products.first.discount, 25);
    expect(hub.json['banners'], isNotEmpty);
    expect(hub.messages, ['x']);
  });

  test('dyqani nuk mund të mbetet bosh', () async {
    final (s, hub) = await start();
    await expectLater(s.admin.save('x', (c) => (c['products'] as List).clear()), throwsA(isA<AdminError>()));
    expect(hub.messages, isEmpty);
  });

  test('produkti i fshehur nuk u del blerësve', () async {
    final (s, _) = await start();
    s.add('trapan');
    await s.admin.save('x', (c) => ((c['products'] as List).first as Json)['hidden'] = true);
    expect(s.catalog.byId('trapan'), isNull);
    expect(s.items, 0);
    expect(s.admin.products.length, s.catalog.products.length + 1);
  });

  test('fotoja zvogëlohet dhe i humb të dhënat e telefonit', () {
    final pic = img.Image(width: 2400, height: 1200, numChannels: 4);
    pic.exif.imageIfd['Make'] = 'TelefoniIm';
    final out = cleanPhotoSync(Uint8List.fromList(img.encodeJpg(pic)))!;
    final back = img.decodeJpg(out)!;
    expect((back.width, back.height), (1200, 600));
    expect(String.fromCharCodes(out).contains('TelefoniIm'), isFalse);
    expect(cleanPhotoSync(Uint8List.fromList([1, 2, 3])), isNull);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('paneli: çmim i shpejtë, produkt i ri, fshirje, shkronjat x$scale', (t) async {
      t.view.physicalSize = const Size(375 * 3, 667 * 3);
      t.view.devicePixelRatio = 3;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final (s, hub) = (await t.runAsync(start))!;
      await t.pumpWidget(MegaToolsApp(s));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Paneli i dyqanit'));
      await t.pumpAndSettle();

      Future<void> tapOn(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Finder field(String key) =>
          find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextFormField));

      await tapOn(find.byKey(const Key('cmimi-trapan')));
      await t.enterText(field('zbritja'), '99');
      await t.tap(find.text('Ruaje çmimin'));
      await t.pumpAndSettle();
      expect(find.text('Duhet të jetë më i ulët se çmimi'), findsOneWidget);
      await t.enterText(field('zbritja'), '59,90');
      await t.pumpAndSettle();
      expect(find.text('Blerësi e sheh -25%'), findsOneWidget);
      await t.tap(find.text('Ruaje çmimin'));
      await t.pumpAndSettle();
      expect(s.catalog.byId('trapan')!.cents, 5990);
      expect(s.catalog.onSale.single.id, 'trapan');
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('shto-produkt')));
      await t.pumpAndSettle();
      await t.ensureVisible(field('cmimi'));
      await t.enterText(field('cmimi'), '44,99');
      await t.ensureVisible(field('emri'));
      await t.enterText(field('emri'), 'Set veglash');
      await t.tap(find.text('Ruaje'));
      await t.pumpAndSettle();
      expect(s.catalog.products.first.id, 'set-veglash');
      expect(s.catalog.products.first.cents, 4499);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();

      await tapOn(find.byKey(const Key('admin-set-veglash')));
      await tapOn(find.text('Fshije produktin'));
      await t.tap(find.text('Fshije'));
      await t.pumpAndSettle();
      expect(s.catalog.byId('set-veglash'), isNull);
      expect(hub.messages.length, 3);
    });
  }

  testWidgets('dyqani, zbritjet, banerët dhe kategoritë hapen e ruhen', (t) async {
    t.view.physicalSize = const Size(375 * 3, 667 * 3);
    t.view.devicePixelRatio = 3;
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final (s, _) = (await t.runAsync(start))!;
    await t.pumpWidget(MegaToolsApp(s));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Paneli i dyqanit'));
    await t.pumpAndSettle();

    Future<void> visit(String menu, String save, [Future<void> Function()? edit]) async {
      await t.ensureVisible(find.text(menu));
      await t.pumpAndSettle();
      await t.tap(find.text(menu));
      await t.pumpAndSettle();
      await edit?.call();
      await t.tap(find.text(save));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
    }

    await visit('Numri, dërgesa dhe adresa', 'Ruaje', () async {
      await t.enterText(
          find.descendant(of: find.byKey(const Key('numri')), matching: find.byType(TextFormField)), '044 123 456');
    });
    expect(s.catalog.shop.phone, '+38344123456');
    expect(s.catalog.shop.takesOrders, isTrue);
    await visit('Zbritje për shumë produkte', 'Vendos -10% te 12 produkte');
    expect(s.catalog.onSale.length, 12);
    await visit('Banerët te Kreu', 'Ruaji');
    await visit('Kategoritë', 'Ruaji');
    expect(s.catalog.categories.length, 4);
    expect(s.catalog.products.every((Product p) => p.discount != null), isTrue);
  });
}
