import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../admin.dart';
import '../../theme.dart';
import '../../widgets.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key, required this.title, required this.children, this.bottom, this.actions = const []});
  final String title;
  final List<Widget> children, actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          YellowHeader(
            child: Row(children: [
              const BackSquare(),
              const SizedBox(width: 14),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: type(22, w: 800, wide: 108, height: 1.1)),
                ),
              ),
              ...actions,
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ),
        ]),
        bottomNavigationBar: bottom == null ? null : BottomPanel(safeBottom: true, children: [bottom!]),
      );
}

class AdminBox extends StatelessWidget {
  const AdminBox({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: line)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (title != null) ...[
            Semantics(header: true, child: Text(title!, style: type(17, w: 800))),
            const SizedBox(height: 12),
          ],
          ...children,
            ]),
          ),
        ),
      );
}

class AdminField extends StatelessWidget {
  const AdminField(this.label, this.controller,
      {super.key,
      this.hint,
      this.keyboard,
      this.lines = 1,
      this.suffix,
      this.check,
      this.obscure = false,
      this.capital = TextCapitalization.sentences});

  final String label;
  final TextEditingController controller;
  final String? hint, suffix;
  final TextInputType? keyboard;
  final int lines;
  final bool obscure;
  final TextCapitalization capital;
  final String? Function(String)? check;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExcludeSemantics(child: Text(label, style: type(14, w: 700))),
          const SizedBox(height: 6),
          Semantics(
            label: label,
            child: TextFormField(
              controller: controller,
              style: type(16),
              keyboardType: keyboard,
              obscureText: obscure,
              autocorrect: !obscure,
              enableSuggestions: !obscure,
              minLines: lines,
              maxLines: obscure ? 1 : (lines == 1 ? 1 : lines + 4),
              textCapitalization: capital,
              autovalidateMode: AutovalidateMode.onUnfocus,
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              validator: check == null ? null : (v) => check!((v ?? '').trim()),
              decoration: InputDecoration(
                  hintText: hint, suffixText: suffix, suffixStyle: type(16, w: 700), errorMaxLines: 2),
            ),
          ),
        ]),
      );
}

class AdminPick extends StatelessWidget {
  const AdminPick(this.label, this.value, this.options, this.onChanged, {super.key});
  final String label;
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: type(14, w: 700)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: fieldLine, width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: options.containsKey(value) ? value : null,
                dropdownColor: Colors.white,
                style: type(16),
                items: [
                  for (final e in options.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => v == null ? null : onChanged(v),
              ),
            ),
          ),
        ]),
      );
}

class AdminSwitch extends StatelessWidget {
  const AdminSwitch(this.title, this.sub, this.value, this.onChanged, {super.key});
  final String title, sub;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: type(15, w: 700)),
        subtitle: Text(sub, style: type(14, color: muted)),
        value: value,
        activeTrackColor: ink,
        onChanged: onChanged,
      );
}

/// Çmimi i rregullt dhe ai me zbritje, me përqindjen e llogaritur menjëherë.
class PriceFields extends StatelessWidget {
  const PriceFields(this.regular, this.sale, {super.key});
  final TextEditingController regular, sale;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AdminField('Çmimi', regular,
            key: const Key('cmimi'),
            hint: '0,00',
            suffix: '€',
            keyboard: const TextInputType.numberWithOptions(decimal: true),
            check: (v) => (parseCents(v) ?? 0) > 0 ? null : 'Shkruaj çmimin, p.sh. 79,90'),
        AdminField('Çmimi me zbritje', sale,
            key: const Key('zbritja'),
            hint: 'Lëre bosh kur nuk ka zbritje',
            suffix: '€',
            keyboard: const TextInputType.numberWithOptions(decimal: true), check: (v) {
          if (v.isEmpty) return null;
          final s = parseCents(v), r = parseCents(regular.text);
          if (s == null || s == 0) return 'Shkruaj çmimin, p.sh. 59,90';
          if (r != null && s >= r) return 'Duhet të jetë më i ulët se çmimi';
          return null;
        }),
        ListenableBuilder(
          listenable: Listenable.merge([regular, sale]),
          builder: (_, __) {
            final r = parseCents(regular.text), s = parseCents(sale.text);
            if (r == null || s == null || s == 0 || s >= r) return const SizedBox.shrink();
            return Align(
              alignment: Alignment.centerLeft,
              child: Tag('Blerësi e sheh -${((1 - s / r) * 100).round()}%', color: saleRed),
            );
          },
        ),
      ]);

}

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: ink,
      behavior: SnackBarBehavior.floating,
      content: Text(text, style: type(15, w: 500, color: Colors.white)),
    ));
}

Future<bool> confirm(BuildContext context, String title, String text, String yes) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title, style: type(20, w: 800)),
        content: Text(text, style: type(15, color: inkSoft, height: 1.45)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false), child: Text('Anulo', style: type(15, w: 700))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(yes, style: type(15, w: 700, color: danger))),
        ],
      ),
    ) ??
    false;

/// `sale` është emri i fushës te PriceFields, prandaj ngjyra ka emër tjetër.
const saleRed = Color(0xFFC62828);

const savedText = 'U ruajt. Blerësit e shohin brenda pak minutash.';

/// Butoni që ruan: tregon punën dhe gabimin, dhe nuk lejon dy prekje.
class SaveButton extends StatefulWidget {
  const SaveButton(this.label, this.action,
      {super.key, this.color = yellow, this.textColor = ink, this.busy = 'Po ruhet…'});
  final String label;
  final Future<void> Function() action;
  final String busy;
  final Color color, textColor;

  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton> {
  bool _busy = false;

  Future<void> _run() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    try {
      await widget.action();
      HapticFeedback.mediumImpact();
    } on AdminError catch (e) {
      if (mounted) toast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => BigButton(_busy ? widget.busy : widget.label,
      color: widget.color, textColor: widget.textColor, onPressed: _busy ? null : _run);
}
