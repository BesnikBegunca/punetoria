import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'product.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen(this.store, {super.key});
  final Store store;

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  late final _search = TextEditingController(text: widget.store.query);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final hits = store.catalog.search(store.query, store.category);
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          sliver: SliverList.list(children: [
            Semantics(header: true, child: Text('Veglat', style: titleStyle)),
            const SizedBox(height: 14),
            TextField(
              controller: _search,
              onChanged: store.search,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              style: type(16),
              decoration: const InputDecoration(hintText: 'Kërko, p.sh. trapan'),
            ),
          ]),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              _Chip('Të gjitha', store.category == null, () => store.pickCategory(null)),
              for (final c in store.catalog.categories)
                _Chip(c.name, store.category == c.id, () => store.pickCategory(c.id)),
            ]),
          ),
        ),
        if (hits.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            sliver: SliverToBoxAdapter(
              child: Text('Nuk gjetëm vegël me këtë emër. Provo një fjalë tjetër ose zgjidh “Të gjitha”.',
                  style: type(16, color: muted, height: 1.5)),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              crossAxisSpacing: 12,
              mainAxisSpacing: 18,
              mainAxisExtent: 146 + MediaQuery.textScalerOf(context).scale(42) + 48,
            ),
            delegate: SliverChildListDelegate([for (final p in hits) _Card(store, p)]),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.on, this.onTap);
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Semantics(
          selected: on,
          button: true,
          child: Material(
            color: on ? ink : tile,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                child: Text(label, style: type(15, w: 600, color: on ? Colors.white : ink)),
              ),
            ),
          ),
        ),
      );
}

class _Card extends StatelessWidget {
  const _Card(this.store, this.p);
  final Store store;
  final Product p;

  @override
  Widget build(BuildContext context) {
    final n = store.count(p.id);
    return GestureDetector(
      key: Key('vegla-${p.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProductScreen(store, p))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          height: 138,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(12)),
          child: ToolImage(p.image, size: 104),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: type(15, w: 600, height: 1.33)),
        ),
        Row(children: [
          Expanded(child: Text(euro(p.cents), style: type(18, w: 800))),
          IconButton(
            tooltip: 'Shto në shportë: ${p.name}',
            onPressed: () {
              HapticFeedback.lightImpact();
              store.add(p.id);
            },
            style: IconButton.styleFrom(
              backgroundColor: yellow,
              foregroundColor: ink,
              fixedSize: const Size(44, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: n == 0 ? const Icon(Icons.add) : Text('$n', style: type(16, w: 800)),
          ),
        ]),
      ]),
    );
  }
}
