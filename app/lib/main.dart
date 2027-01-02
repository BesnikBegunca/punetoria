import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/cart.dart';
import 'screens/home.dart';
import 'screens/orders.dart';
import 'screens/tools.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await Store.open();
  runApp(MegaToolsApp(store));
  await store.admin.restore();
  unawaited(store.refreshCatalog());
  // Kur aplikacioni hapet prapë, merren çmimet e fundit.
  AppLifecycleListener(onResume: store.refreshCatalog);
}

class MegaToolsApp extends StatelessWidget {
  const MegaToolsApp(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'MegaTools',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // Shkronjat e mëdha të iPhone-it respektohen, deri aty ku ekranet nuk prishen.
        builder: (context, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
        home: Shell(store),
      );
}

class Shell extends StatelessWidget {
  const Shell(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => Scaffold(
            body: switch (store.tab) {
              0 => HomeScreen(store),
              1 => ToolsScreen(store),
              2 => CartScreen(store),
              _ => OrdersScreen(store),
            },
            bottomNavigationBar: _Nav(store),
          ),
        ),
      );
}

class _Nav extends StatelessWidget {
  const _Nav(this.store);
  final Store store;

  static const _tabs = [
    ('Kreu', Icons.home_outlined),
    ('Veglat', Icons.handyman_outlined),
    ('Shporta', Icons.shopping_basket_outlined),
    ('Porositë', Icons.receipt_long_outlined),
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: line))),
        child: SafeArea(
          top: false,
          child: Row(children: [
            for (final (i, (name, icon)) in _tabs.indexed) Expanded(child: _tab(i, name, icon)),
          ]),
        ),
      );

  Widget _tab(int i, String name, IconData icon) {
    final on = store.tab == i;
    return Semantics(
      selected: on,
      button: true,
      child: GestureDetector(
        key: Key('tab$i'),
        behavior: HitTestBehavior.opaque,
        onTap: () => store.goTo(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Badge(
              isLabelVisible: i == 2 && store.items > 0,
              backgroundColor: ink,
              label: Text('${store.items}', style: type(12, w: 800, color: Colors.white)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                decoration: BoxDecoration(
                    color: on ? yellow : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: on ? ink : muted),
              ),
            ),
            const SizedBox(height: 3),
            Text(name, style: type(12, w: on ? 800 : 500, color: on ? ink : muted)),
          ]),
        ),
      ),
    );
  }
}
