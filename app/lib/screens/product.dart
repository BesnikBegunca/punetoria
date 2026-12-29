import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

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
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(children: [
          ListView(padding: EdgeInsets.zero, children: [
            Pegboard(
              radius: 0,
              gap: 26,
              hole: 2.6,
              child: Container(
                height: 300 + top,
                padding: EdgeInsets.only(top: top),
                alignment: Alignment.center,
                child: ToolImage(p.image, size: 232),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(keepUnits(p.name), style: type(25, w: 800, wide: 110, height: 1.12)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(euro(p.cents), style: type(25, w: 800, height: 1.12)),
                ]),
                const SizedBox(height: 14),
                Text(p.description, style: type(16, color: inkSoft, height: 1.5)),
                const SizedBox(height: 14),
                for (final (name, value) in p.specs)
                  Container(
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: line))),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(children: [
                      Text(name, style: type(15, color: muted)),
                      const SizedBox(width: 16),
                      Expanded(child: Text(value, textAlign: TextAlign.right, style: type(15, w: 700))),
                    ]),
                  ),
              ]),
            ),
          ]),
          Positioned(left: 12, top: top + 8, child: const BackSquare()),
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
            Expanded(child: BigButton('Shto në shportë', onPressed: _add)),
          ]),
        ]),
      ),
    );
  }
}
