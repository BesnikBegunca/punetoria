import 'package:flutter/material.dart';

import '../models.dart';
import '../send.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen(this.store, {super.key});
  final Store store;

  Future<void> _forget(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('T’i fshijmë të dhënat?', style: type(20, w: 800)),
        content: Text(
            'Porositë, emri, telefoni dhe adresa fshihen nga ky telefon. Kjo nuk e anulon porosinë te dyqani.',
            style: type(15, color: inkSoft, height: 1.45)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Jo, ruaji', style: type(15, w: 700, color: blue))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Fshiji', style: type(15, w: 700, color: danger))),
        ],
      ),
    );
    if (yes ?? false) await store.forgetMe();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
        Semantics(header: true, child: Text('Porositë', style: titleStyle)),
        const SizedBox(height: 10),
        Text(
          store.orders.isEmpty
              ? 'Ende nuk ke porosi. Kur të porositësh, këtu e gjen çfarë ke marrë.'
              : 'Porosia vlen kur e dërgon mesazhin dhe dyqani ta konfirmon.',
          style: type(16, color: inkSoft, height: 1.5),
        ),
        const SizedBox(height: 18),
        for (final (i, o) in store.orders.indexed) _OrderCard(store, o, latest: i == 0),
        if (store.orders.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _forget(context),
              child: Text('Fshij të dhënat e mia nga telefoni', style: type(15, w: 600, color: danger)),
            ),
          ),
      ]);
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.store, this.o, {required this.latest});
  final Store store;
  final Order o;
  final bool latest;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(o.dateText, style: type(18, w: 800))),
            Text(euro(o.total), style: type(18, w: 800)),
          ]),
          const SizedBox(height: 10),
          Pegboard(
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
            child: LayoutBuilder(
              builder: (context, c) => Wrap(runSpacing: 14, children: [
                for (final l in o.lines)
                  SizedBox(
                    width: c.maxWidth / 3 - .01,
                    child: Semantics(
                      label: '${l.name}, ${l.count} copë',
                      excludeSemantics: true,
                      child: HangingTool(l.image, '${l.count} copë', size: 80),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          Text(o.pickup ? 'E merr vetë në dyqan' : 'Dërgesa: ${o.address}',
              style: type(15, color: muted, height: 1.4)),
          if (latest && store.catalog.shop.takesOrders) ...[
            const SizedBox(height: 10),
            BigButton('Hape prapë mesazhin',
                color: tile, onPressed: () => sendOrder(context, Channel.whatsapp, store.catalog.shop, o)),
          ],
        ]),
      );
}
