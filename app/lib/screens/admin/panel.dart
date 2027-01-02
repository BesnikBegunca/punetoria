import 'package:flutter/material.dart';

import '../../admin.dart';
import '../../models.dart';
import '../../store.dart';
import '../../theme.dart';
import '../../widgets.dart';
import 'common.dart';
import 'product_edit.dart';
import 'settings.dart';

enum _Show { all, sale, noPhoto, hidden }

class AdminPanel extends StatefulWidget {
  const AdminPanel(this.store, {super.key});
  final Store store;

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final _search = TextEditingController();
  _Show _show = _Show.all;
  String? _error;

  Admin get admin => widget.store.admin;

  @override
  void initState() {
    super.initState();
    if (admin.json == null) _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      await admin.load();
    } on AdminError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Future<void> _signOut() async {
    if (!await confirm(context, 'Të dalësh?', 'Për të hyrë prapë të duhet çelësi i GitHub-it.', 'Dil')) return;
    await admin.signOut();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _deleteSamples(int n) async {
    if (!await confirm(context, 'T’i fshish veglat pa foto?',
        'Fshihen $n produkte që nuk kanë foto të vërtetë. Produktet me foto mbeten.', 'Fshiji')) {
      return;
    }
    try {
      await admin.save('Fshiva veglat pa foto', (c) {
        (c['products'] as List).removeWhere((p) => !Product.fromJson(p as Json).hasPhoto);
      });
      if (mounted) toast(context, savedText);
    } on AdminError catch (e) {
      if (mounted) toast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: admin,
        builder: (context, _) => AdminPage(
          title: 'Paneli i dyqanit',
          actions: [
            IconButton(tooltip: 'Dil', onPressed: _signOut, icon: const Icon(Icons.logout, color: ink)),
          ],
          bottom: admin.json == null
              ? null
              : BigButton('Shto produkt',
                  key: const Key('shto-produkt'), onPressed: () => _open(ProductEdit(widget.store))),
          children: admin.json == null ? _waiting() : _content(),
        ),
      );

  List<Widget> _waiting() => [
        if (_error == null)
          const Padding(
              padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: ink)))
        else ...[
          Text(_error!, style: type(16, height: 1.5)),
          const SizedBox(height: 16),
          BigButton('Provo prapë', onPressed: _load),
        ],
      ];

  List<Widget> _content() {
    final all = [for (final p in admin.products) Product.fromJson(p)];
    final noPhoto = all.where((p) => !p.hasPhoto).length;
    final shown = [
      for (final p in all)
        if (plain(p.name).contains(plain(_search.text)) &&
            switch (_show) {
              _Show.all => true,
              _Show.sale => p.oldCents != null,
              _Show.noPhoto => !p.hasPhoto,
              _Show.hidden => p.hidden,
            })
          p,
    ];
    return [
      if (!widget.store.catalog.shop.takesOrders)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: const Color(0xFFFDECEA),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _open(ShopEdit(widget.store)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const Icon(Icons.phone_disabled_outlined, color: danger),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Shto numrin e dyqanit. Pa të, blerësit nuk mund të porosisin.',
                        style: type(15, w: 600, color: danger, height: 1.35)),
                  ),
                  const Icon(Icons.chevron_right, color: danger),
                ]),
              ),
            ),
          ),
        ),
      Row(children: [
        _stat('Produkte', all.length, _Show.all),
        const SizedBox(width: 8),
        _stat('Në ofertë', all.where((p) => p.oldCents != null).length, _Show.sale),
        const SizedBox(width: 8),
        _stat('Pa foto', noPhoto, _Show.noPhoto),
        const SizedBox(width: 8),
        _stat('Të fshehura', all.where((p) => p.hidden).length, _Show.hidden),
      ]),
      const SizedBox(height: 12),
      AdminBox(children: [
        _menu(Icons.percent, 'Zbritje për shumë produkte', DiscountEdit(widget.store)),
        _menu(Icons.view_carousel_outlined, 'Banerët te Kreu', BannersEdit(widget.store)),
        _menu(Icons.category_outlined, 'Kategoritë', CategoriesEdit(widget.store)),
        _menu(Icons.storefront_outlined, 'Numri, dërgesa dhe adresa', ShopEdit(widget.store)),
      ]),
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        autocorrect: false,
        style: type(16),
        decoration: const InputDecoration(
            hintText: 'Kërko produktin', prefixIcon: Icon(Icons.search, color: ink)),
      ),
      const SizedBox(height: 12),
      if (_show == _Show.noPhoto && noPhoto > 0 && noPhoto < all.length)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: BigButton('Fshiji të gjitha pa foto ($noPhoto)',
              color: tile, textColor: danger, onPressed: () => _deleteSamples(noPhoto)),
        ),
      if (shown.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text('Asnjë produkt këtu.', style: type(16, color: muted)),
        ),
      for (final p in shown) _row(p),
    ];
  }

  Widget _stat(String label, int n, _Show show) {
    final on = _show == show;
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? ink : Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), side: BorderSide(color: on ? ink : line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _show = show),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Column(children: [
                Text('$n', style: type(21, w: 800, color: on ? yellow : ink)),
                FittedBox(child: Text(label, style: type(12.5, w: 600, color: on ? Colors.white : muted))),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu(IconData icon, String label, Widget page) => InkWell(
        onTap: () => _open(page),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(children: [
            Icon(icon, size: 22, color: ink),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: type(15, w: 600))),
            const Icon(Icons.chevron_right, color: muted),
          ]),
        ),
      );

  Widget _row(Product p) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: line)),
          child: InkWell(
            key: Key('admin-${p.id}'),
            borderRadius: BorderRadius.circular(14),
            onTap: () => _open(ProductEdit(widget.store, product: p)),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                Opacity(opacity: p.hidden ? .4 : 1, child: ToolTile(p.image, box: 60, size: 50, radius: 10)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(keepUnits(p.name),
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: type(15, w: 600, height: 1.25)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Flexible(child: PriceText(p, size: 16)),
                      if (p.discount != null) ...[
                        const SizedBox(width: 6),
                        Tag('-${p.discount}%', color: sale),
                      ],
                      if (p.hidden) ...[
                        const SizedBox(width: 6),
                        const Tag('Fshehur', color: muted),
                      ],
                    ]),
                  ]),
                ),
                IconButton(
                  key: Key('cmimi-${p.id}'),
                  tooltip: 'Ndrysho çmimin: ${p.name}',
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.white,
                    builder: (_) => _PriceSheet(widget.store, p),
                  ),
                  icon: const Icon(Icons.euro, color: ink),
                ),
              ]),
            ),
          ),
        ),
      );
}

/// Ndryshimi i shpejtë i çmimit, pa e hapur krejt produktin.
class _PriceSheet extends StatefulWidget {
  const _PriceSheet(this.store, this.p);
  final Store store;
  final Product p;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  final _form = GlobalKey<FormState>();
  late final _regular = TextEditingController(text: centsInput(widget.p.regularCents));
  late final _sale = TextEditingController(text: widget.p.oldCents == null ? '' : centsInput(widget.p.cents));

  @override
  void dispose() {
    _regular.dispose();
    _sale.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final regular = parseCents(_regular.text)!;
    final sale = parseCents(_sale.text);
    await widget.store.admin.save('Çmimi: ${widget.p.name}', (c) {
      for (final x in c['products'] as List) {
        if ((x as Json)['id'] == widget.p.id) setPrice(x, regular, sale);
      }
    });
    if (!mounted) return;
    final messenger = Navigator.of(context);
    toast(context, savedText);
    messenger.pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(keepUnits(widget.p.name), style: type(19, w: 800, height: 1.2)),
                    const SizedBox(height: 16),
                    PriceFields(_regular, _sale),
                    const SizedBox(height: 14),
                    SaveButton('Ruaje çmimin', _save),
                  ]),
            ),
          ),
        ),
      );
}
