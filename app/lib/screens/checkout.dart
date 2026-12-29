import 'package:flutter/material.dart';

import '../models.dart';
import '../send.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen(this.store, {super.key});
  final Store store;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.store.buyerName);
  late final _phone = TextEditingController(text: widget.store.buyerPhone);
  late final _address = TextEditingController(text: widget.store.buyerAddress);
  bool _pickup = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _send(Channel channel) async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final store = widget.store;
    final order = store.draft(name: _name.text, phone: _phone.text, address: _address.text, pickup: _pickup);
    final opened = await sendOrder(context, channel, store.catalog.shop, order);
    if (!mounted) return;
    if (!opened) {
      setState(() => _busy = false);
      return;
    }
    store.place(order);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final store = widget.store;
          final shop = store.catalog.shop;
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Form(
                key: _form,
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const BackSquare(),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(_pickup ? 'Kush e merr?' : 'Ku ta sjellim?',
                              style: type(25, w: 800, wide: 115, height: 1.1)),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 18),
                    _Field(
                      'Emri dhe mbiemri',
                      _name,
                      hints: const [AutofillHints.name],
                      capital: TextCapitalization.words,
                      check: (v) => v.length < 3 ? 'Shkruaj emrin dhe mbiemrin' : null,
                    ),
                    _Field(
                      'Numri i telefonit',
                      _phone,
                      hint: '04X XXX XXX',
                      hints: const [AutofillHints.telephoneNumber],
                      keyboard: TextInputType.phone,
                      check: (v) => v.replaceAll(RegExp(r'\D'), '').length < 8 ? 'Shkruaj numrin e plotë' : null,
                    ),
                    if (!_pickup)
                      _Field(
                        'Qyteti dhe adresa',
                        _address,
                        hint: 'p.sh. Ferizaj, rruga dhe numri',
                        hints: const [AutofillHints.fullStreetAddress],
                        capital: TextCapitalization.words,
                        check: (v) => v.length < 5 ? 'Shkruaj qytetin dhe adresën' : null,
                      ),
                    Text('Pagesa', style: type(15, w: 700)),
                    const SizedBox(height: 8),
                    _Option(
                      'Para në dorë',
                      'Paguan kur të vjen vegla',
                      on: !_pickup,
                      onTap: () => setState(() => _pickup = false),
                    ),
                    const SizedBox(height: 8),
                    _Option(
                      'E marr vetë në dyqan',
                      shop.pickupAddress.isEmpty ? 'Paguan në arkë' : 'Paguan në arkë, ${shop.pickupAddress}',
                      on: _pickup,
                      onTap: () => setState(() => _pickup = true),
                    ),
                  ]),
                ),
              ),
            ),
            bottomNavigationBar: BottomPanel(safeBottom: true, children: [
              ValueRow('Gjithsej', euro(store.subtotal + store.fee(pickup: _pickup)), total: true),
              const SizedBox(height: 8),
              if (shop.takesOrders) ...[
                BigButton('Porosit me WhatsApp', onPressed: _busy ? null : () => _send(Channel.whatsapp)),
                const SizedBox(height: 8),
                BigButton('Porosit me SMS', color: tile, onPressed: _busy ? null : () => _send(Channel.sms)),
              ] else
                Text('Dyqani ende nuk pranon porosi në aplikacion. Shporta jote mbetet e ruajtur.',
                    style: type(15, w: 600, color: danger, height: 1.4)),
            ]),
          );
        },
      );
}

class _Field extends StatelessWidget {
  const _Field(
    this.label,
    this.controller, {
    this.hint,
    required this.hints,
    this.keyboard,
    this.capital = TextCapitalization.none,
    required this.check,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final List<String> hints;
  final TextInputType? keyboard;
  final TextCapitalization capital;
  final String? Function(String) check;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExcludeSemantics(child: Text(label, style: type(15, w: 700))),
          const SizedBox(height: 6),
          Semantics(
            label: label,
            child: TextFormField(
              controller: controller,
              style: type(16),
              autofillHints: hints,
              keyboardType: keyboard,
              textCapitalization: capital,
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUnfocus,
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              validator: (v) => check((v ?? '').trim()),
              decoration: InputDecoration(hintText: hint),
            ),
          ),
        ]),
      );
}

class _Option extends StatelessWidget {
  const _Option(this.title, this.sub, {required this.on, required this.onTap});
  final String title, sub;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: on ? blue : line, width: 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: on ? blue : const Color(0xFF6B7690), width: on ? 6 : 2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: type(15, w: 700)),
                    Text(sub, style: type(14, color: muted)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}
