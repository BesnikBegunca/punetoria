import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:megatools/main.dart';
import 'package:megatools/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('Archivo')
      ..addFont(File('assets/fonts/Archivo.ttf').readAsBytes().then((b) => ByteData.sublistView(b)));
    await font.load();
  });

  Future<Store> start(WidgetTester t, {String phone = '', double scale = 1}) async {
    t.view.physicalSize = const Size(375 * 3, 667 * 3); // iPhone SE, ekrani më i vogël
    t.view.devicePixelRatio = 3;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({});
    final text = File('assets/katalogu.json')
        .readAsStringSync()
        .replaceFirst(RegExp('"phone": "[^"]*"'), '"phone": "$phone"');
    final s = Store(await SharedPreferences.getInstance(), Store.parseCatalog(text)!);
    await t.pumpWidget(MegaToolsApp(s));
    await t.pumpAndSettle();
    return s;
  }

  for (final scale in [1.0, 1.3]) {
    testWidgets('nga muri te porosia, shkronjat x$scale', (t) async {
      final s = await start(t, phone: '+383 44 000 000', scale: scale);
      await t.tap(find.byKey(const Key('tab1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('shto-cekic')));
      await t.pumpAndSettle();
      expect(s.count('cekic'), 1);

      await t.enterText(find.byType(TextField), 'trapan');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('vegla-trapan')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('blej')));
      await t.pumpAndSettle();
      expect(s.tab, 2);
      expect(s.items, 2);

      await t.tap(find.text('Vazhdo te porosia'));
      await t.pumpAndSettle();
      await t.tap(find.text('Porosit me WhatsApp'));
      await t.pumpAndSettle();
      expect(find.text('Shkruaj emrin dhe mbiemrin'), findsOneWidget);
      expect(s.orders, isEmpty);
    });
  }

  testWidgets('kreu: banerët, kategoritë dhe kërkimi', (t) async {
    final s = await start(t, scale: 1.3);
    expect(find.text('Vegla për çdo punë'), findsOneWidget);
    await t.tap(find.text('Kërko në të gjitha veglat'));
    await t.pumpAndSettle();
    expect(s.tab, 1);
    expect(t.testTextInput.isVisible, isTrue);
  });

  testWidgets('të preferuarat', (t) async {
    final s = await start(t);
    s.toggleFavorite('dana');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Të preferuarat'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('vegla-dana')), findsOneWidget);
    await t.tap(find.byTooltip('Hiq nga të preferuarat: Dana universale 180 mm'));
    await t.pumpAndSettle();
    expect(find.textContaining('Ende nuk ke ruajtur'), findsOneWidget);
  });

  testWidgets('pa numër dyqani nuk pranohen porosi', (t) async {
    final s = await start(t);
    s.add('dana');
    s.goTo(2);
    await t.pumpAndSettle();
    await t.tap(find.text('Vazhdo te porosia'));
    await t.pumpAndSettle();
    expect(find.text('Porosit me WhatsApp'), findsNothing);
    expect(find.textContaining('ende nuk pranon porosi'), findsOneWidget);
  });

  testWidgets('porositë dhe fshirja e të dhënave', (t) async {
    final s = await start(t, scale: 1.3);
    s.add('dana');
    s.place(s.draft(name: 'Arta Test', phone: '044000000', address: 'Ferizaj, Rruga 1', pickup: false));
    await t.pumpAndSettle();
    expect(find.text('1 copë'), findsOneWidget);
    await t.tap(find.text('Fshij të dhënat e mia nga telefoni'));
    await t.pumpAndSettle();
    await t.tap(find.text('Fshiji'));
    await t.pumpAndSettle();
    expect(s.orders, isEmpty);
  });
}
