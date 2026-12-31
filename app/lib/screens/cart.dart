import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'checkout.dart';

class CartScreen extends StatelessWidget {
  const CartScreen(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final fee = store.fee(pickup: false);
    final products = store.cartProducts;
    return Column(children: [
      const PageTitle('Shporta'),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
          if (products.isEmpty) ...[
            Text('Shporta është bosh. Shto veglat që të duhen dhe i gjen këtu.',
                style: type(16, color: inkSoft, height: 1.5)),
            const SizedBox(height: 16),
            BigButton('Shiko veglat', onPressed: () => store.openTools()),
          ],
          for (final p in products) _Line(store, p),
        ]),
      ),
      if (products.isNotEmpty)
        BottomPanel(children: [
          ValueRow('Veglat', euro(store.subtotal)),
          ValueRow('Dërgesa', fee == 0 ? 'Falas' : euro(fee)),
          ValueRow('Gjithsej', euro(store.subtotal + fee), total: true),
          const SizedBox(height: 8),
          BigButton(
            'Vazhdo te porosia',
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CheckoutScreen(store))),
          ),
        ]),
    ]);
  }
}

class _Line extends StatelessWidget {
  const _Line(this.store, this.p);
  final Store store;
  final Product p;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
            color: Colors.white, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ToolTile(p.image, box: 88, size: 68),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: type(15, w: 600, height: 1.3)),
              const SizedBox(height: 8),
              Row(children: [
                CountStepper(name: p.name, value: store.count(p.id), onChanged: (n) => store.setCount(p.id, n)),
                Expanded(
                  child: Text(euro(p.cents * store.count(p.id)),
                      textAlign: TextAlign.right, style: type(17, w: 800)),
                ),
              ]),
            ]),
          ),
        ]),
      );
}
