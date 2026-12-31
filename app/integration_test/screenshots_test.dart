import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:megatools/main.dart';
import 'package:megatools/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hap çdo ekran në simulatorin e iPhone-it dhe e fotografon.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('screenshots', (t) async {
    await (await SharedPreferences.getInstance()).clear();
    final s = await Store.open();
    await t.pumpWidget(MegaToolsApp(s));

    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await t.pump();
      }
    }

    Future<void> shot(String name) async {
      await settle();
      await binding.takeScreenshot(name);
    }

    s.add('dana');
    s.toggleFavorite('trapan');
    await shot('1_kreu');
    s.goTo(1);
    await shot('2_veglat');
    await t.tap(find.byKey(const Key('vegla-trapan')));
    await shot('3_produkti');
    await t.tap(find.byKey(const Key('blej')));
    s.add('doreza', 2);
    await shot('4_shporta');
    await t.tap(find.text('Vazhdo te porosia'));
    await shot('5_porosia');
    await t.tap(find.byTooltip('Kthehu'));
    await settle();
    s.place(s.draft(name: 'Arta Test', phone: '044 000 000', address: 'Ferizaj, Rruga 1', pickup: false));
    await shot('6_porosite');
  });
}
