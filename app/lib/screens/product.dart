import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

void openProduct(BuildContext context, Store store, Product p) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProductScreen(store, p)));

class ProductScreen extends StatefulWidget {
  const ProductScreen(this.store, this.product, {super.key});
  final Store store;
  final Product product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int _n = 1;

  void _add() {
    HapticFeedback.lightImpact();
    widget.store.add(widget.product.id, _n);
    widget.store.goTo(2);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: widget.store, builder: (_, __) => _page());

  Widget _page() {
    final p = widget.product;
    final store = widget.store;
    final shop = store.catalog.shop;
    final top = MediaQuery.paddingOf(context).top;
    final similar = [
      for (final x in store.catalog.inCategory(p.category))
        if (x.id != p.id) x,
    ];
    return Scaffold(
      body: Stack(children: [
        ListView(padding: EdgeInsets.zero, children: [
          Container(
            height: 290 + top,
            color: Colors.white,
            padding: EdgeInsets.only(top: top),
            alignment: Alignment.center,
            child: p.hasPhoto ? _Gallery(p.photos) : ToolImage(p.image, size: 220),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (p.isNew) const Padding(padding: EdgeInsets.only(bottom: 8), child: Tag('Risi', color: ink)),
              Semantics(
                header: true,
                child: Text(keepUnits(p.name), style: type(23, w: 800, wide: 106, height: 1.15)),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Flexible(child: PriceText(p, size: 27)),
                if (p.discount != null) ...[
                  const SizedBox(width: 10),
                  Tag('-${p.discount}%', color: sale),
                ],
              ]),
            ]),
          ),
          const SizedBox(height: 10),
          _Box(children: [
            _info(Icons.local_shipping_outlined, shop.deliveryNote.isEmpty ? 'Dërgesa' : shop.deliveryNote,
                shop.feeCents == 0 ? 'Falas' : euro(shop.feeCents)),
            _info(Icons.payments_outlined, 'Pagesa', 'Para në dorë'),
          ]),
          const SizedBox(height: 10),
          _Box(children: [
            Text('Përshkrimi', style: type(17, w: 800)),
            const SizedBox(height: 6),
            Text(p.description, style: type(15.5, color: inkSoft, height: 1.5)),
            const SizedBox(height: 12),
            for (final (name, value) in p.specs)
              Container(
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: line))),
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(children: [
                  Text(name, style: type(15, color: muted)),
                  const SizedBox(width: 16),
                  Expanded(child: Text(value, textAlign: TextAlign.right, style: type(15, w: 700))),
                ]),
              ),
          ]),
          if (similar.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
              child: Semantics(header: true, child: Text('Të ngjashme', style: type(19, w: 800, wide: 106))),
            ),
            ProductRow(store, similar),
          ],
          const SizedBox(height: 24),
        ]),
        Positioned(left: 12, top: top + 6, child: const BackSquare()),
        Positioned(right: 12, top: top + 6, child: HeartButton(store, p)),
      ]),
      bottomNavigationBar: BottomPanel(safeBottom: true, children: [
        Row(children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: fieldLine, width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: CountStepper(name: p.name, value: _n, min: 1, onChanged: (v) => setState(() => _n = v)),
          ),
          const SizedBox(width: 10),
          Expanded(child: BigButton('Shto në shportë', key: const Key('blej'), onPressed: _add)),
        ]),
      ]),
    );
  }

  Widget _info(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 22, color: ink),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: type(15))),
          const SizedBox(width: 12),
          Text(value, style: type(15, w: 700)),
        ]),
      );
}

class _Gallery extends StatefulWidget {
  const _Gallery(this.photos);
  final List<String> photos;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) => Stack(children: [
        PageView(
          onPageChanged: (i) => setState(() => _page = i),
          children: [
            for (final url in widget.photos)
              Center(child: ToolImage(url, size: 276, width: MediaQuery.sizeOf(context).width)),
          ],
        ),
        if (widget.photos.length > 1)
          Positioned(right: 16, bottom: 10, child: Tag('${_page + 1} / ${widget.photos.length}', color: ink)),
      ]);
}

class _Box extends StatelessWidget {
  const _Box({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}
