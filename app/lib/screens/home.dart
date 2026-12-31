import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final note = store.catalog.shop.deliveryNote;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Semantics(header: true, child: Text('MegaTools Kosova', style: titleStyle)),
          if (note.isNotEmpty) Text(note, style: type(13, color: muted)),
        ],
      ),
      const SizedBox(height: 16),
      Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: fieldLine, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => store.openTools(),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(children: [
              const Icon(Icons.search, size: 22, color: ink),
              const SizedBox(width: 10),
              Expanded(child: Text('Çfarë vegle të duhet?', style: type(15, color: muted))),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Pegboard(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _OnBoard(Text('Merre nga muri', style: type(21, w: 800, wide: 110, color: Colors.white))),
          _OnBoard(Text('Prek veglën dhe shkon në shportë.', style: type(14, color: Colors.white))),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) => Wrap(runSpacing: 14, children: [
              for (final p in store.catalog.products.take(6))
                SizedBox(width: c.maxWidth / 3 - .01, child: _WallTool(store, p)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 20),
      Semantics(header: true, child: Text('Zgjidh sipas punës', style: type(18, w: 800, wide: 110))),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, c) => Wrap(spacing: 8, runSpacing: 8, children: [
          for (final cat in store.catalog.categories)
            SizedBox(width: (c.maxWidth - 8) / 2 - .01, child: _CategoryButton(store, cat)),
        ]),
      ),
    ]);
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton(this.store, this.cat);
  final Store store;
  final Category cat;

  @override
  Widget build(BuildContext context) => Material(
        color: tile,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => store.openTools(category: cat.id),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              ToolTile(cat.icon, box: 48, size: 38, radius: 8),
              const SizedBox(width: 10),
              Expanded(child: Text(cat.name, style: type(15, w: 700, height: 1.25))),
            ]),
          ),
        ),
      );
}

/// Teksti mbi mur mbulon vrimat, që të lexohet lehtë.
class _OnBoard extends StatelessWidget {
  const _OnBoard(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Container(color: blue, padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), child: child);
}

class _WallTool extends StatelessWidget {
  const _WallTool(this.store, this.p);
  final Store store;
  final Product p;

  @override
  Widget build(BuildContext context) {
    final taken = store.count(p.id) > 0;
    void toggle() {
      HapticFeedback.lightImpact();
      store.setCount(p.id, taken ? 0 : 1);
    }

    return Semantics(
      button: true,
      toggled: taken,
      label: '${p.name}, ${euro(p.cents)}${taken ? ', në shportë' : ''}',
      excludeSemantics: true,
      onTap: toggle,
      child: GestureDetector(
        key: Key('muri-${p.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: HangingTool(p.image, taken ? 'Në shportë' : euro(p.cents), taken: taken),
      ),
    );
  }
}
