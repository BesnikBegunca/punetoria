import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen(this.store, {super.key});
  final Store store;

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  late final _search = TextEditingController(text: widget.store.query);
  bool _focus = false;

  @override
  void initState() {
    super.initState();
    _focus = widget.store.focusSearch;
    widget.store.focusSearch = false;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final hits = store.catalog.search(store.query, store.category, store.sort);
    return Column(children: [
      YellowHeader(
        child: TextField(
          controller: _search,
          autofocus: _focus,
          onChanged: store.search,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          style: type(16),
          decoration: InputDecoration(
            hintText: 'Kërko, p.sh. trapan',
            prefixIcon: const Icon(Icons.search, color: ink),
            suffixIcon: store.query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Pastro kërkimin',
                    icon: const Icon(Icons.close, color: ink),
                    onPressed: () {
                      _search.clear();
                      store.search('');
                    },
                  ),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            enabledBorder: _pill(Colors.white),
            focusedBorder: _pill(ink),
          ),
        ),
      ),
      Expanded(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 10, 0),
                child: Row(children: [
                  _Chip('Të gjitha', store.category == null, () => store.pickCategory(null)),
                  for (final c in store.catalog.categories)
                    _Chip(c.name, store.category == c.id, () => store.pickCategory(c.id)),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                child: Row(children: [
                  Expanded(
                    child: Text(hits.length == 1 ? '1 vegël' : '${hits.length} vegla',
                        style: type(14, w: 600, color: muted)),
                  ),
                  PopupMenuButton<SortBy>(
                    tooltip: 'Rendit veglat',
                    initialValue: store.sort,
                    onSelected: store.sortBy,
                    color: Colors.white,
                    itemBuilder: (_) => [
                      for (final s in SortBy.values)
                        PopupMenuItem(value: s, child: Text(s.label, style: type(15, w: s == store.sort ? 800 : 500))),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.swap_vert, size: 20, color: ink),
                        const SizedBox(width: 4),
                        Text(store.sort.label, style: type(14, w: 700)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
            if (hits.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: Text('Nuk gjetëm vegël me këtë emër. Provo një fjalë tjetër ose zgjidh “Të gjitha”.',
                      style: type(16, color: inkSoft, height: 1.5)),
                ),
              ),
            ProductGrid(store, hits),
          ],
        ),
      ),
    ]);
  }

  static OutlineInputBorder _pill(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: c, width: 2));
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
            color: on ? ink : Colors.white,
            shape: StadiumBorder(side: BorderSide(color: on ? ink : line)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                child: Text(label, style: type(14, w: 600, color: on ? Colors.white : ink)),
              ),
            ),
          ),
        ),
      );
}
