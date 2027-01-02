import 'package:flutter/material.dart';

import '../models.dart';
import '../send.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'admin/login.dart';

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
              child: Text('Jo, ruaji', style: type(15, w: 700, color: ink))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Fshiji', style: type(15, w: 700, color: danger))),
        ],
      ),
    );
    if (yes ?? false) await store.forgetMe();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        const PageTitle('Porositë'),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            Text(
              store.orders.isEmpty
                  ? 'Ende nuk ke porosi. Kur të porositësh, këtu e gjen çfarë ke marrë.'
                  : 'Porosia vlen kur e dërgon mesazhin dhe dyqani ta konfirmon.',
              style: type(16, color: inkSoft, height: 1.5),
            ),
            const SizedBox(height: 16),
            for (final (i, o) in store.orders.indexed) _OrderCard(store, o, latest: i == 0),
            if (store.orders.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => _forget(context),
                  child: Text('Fshij të dhënat e mia nga telefoni', style: type(15, w: 600, color: danger)),
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('hyrja-admin'),
                onPressed: () => openAdmin(context, store),
                icon: const Icon(Icons.storefront_outlined, size: 20, color: ink),
                label: Text('Hyrja e dyqanit', style: type(15, w: 600)),
              ),
            ),
          ]),
        ),
      ]);
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.store, this.o, {required this.latest});
  final Store store;
  final Order o;
  final bool latest;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(o.dateText, style: type(17, w: 800))),
            Text(euro(o.total), style: type(17, w: 800)),
          ]),
          const SizedBox(height: 10),
          for (final l in o.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                ToolTile(l.image, box: 52, size: 42, radius: 10),
                const SizedBox(width: 12),
                Expanded(child: Text(keepUnits(l.name), style: type(15, w: 500, height: 1.3))),
                const SizedBox(width: 8),
                Text('${l.count} copë', style: type(14, w: 700, color: muted)),
              ]),
            ),
          const SizedBox(height: 4),
          Text(o.pickup ? 'E merr vetë në dyqan' : 'Dërgesa: ${o.address}',
              style: type(15, color: muted, height: 1.4)),
          if (latest && store.catalog.shop.takesOrders) ...[
            const SizedBox(height: 12),
            BigButton('Hape prapë mesazhin',
                color: tile, onPressed: () => sendOrder(context, Channel.whatsapp, store.catalog.shop, o)),
          ],
        ]),
      );
}
