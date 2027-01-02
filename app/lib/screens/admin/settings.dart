import 'package:flutter/material.dart';

import '../../admin.dart';
import '../../models.dart';
import '../../store.dart';
import '../../theme.dart';
import '../../widgets.dart';
import 'common.dart';

/// Vizatimet që vijnë me aplikacionin.
const drawings = {
  'trapan': 'Trapan',
  'sharre': 'Sharrë',
  'smerilues': 'Smerilues',
  'cekic': 'Çekiç',
  'celes': 'Çelës',
  'dana': 'Dana',
  'kacavide': 'Kaçavidë',
  'meter': 'Metër',
  'nivel': 'Nivelizues',
  'kend': 'Kënddrejtë',
  'helmete': 'Helmetë',
  'doreza': 'Doreza',
};

class ShopEdit extends StatefulWidget {
  const ShopEdit(this.store, {super.key});
  final Store store;

  @override
  State<ShopEdit> createState() => _ShopEditState();
}

class _ShopEditState extends State<ShopEdit> {
  final _form = GlobalKey<FormState>();
  late final Shop _shop = widget.store.catalog.shop;
  late final _phone = TextEditingController(text: _shop.phone);
  late final _fee = TextEditingController(text: centsInput(_shop.feeCents));
  late final _note = TextEditingController(text: _shop.deliveryNote);
  late final _address = TextEditingController(text: _shop.pickupAddress);

  @override
  void dispose() {
    for (final c in [_phone, _fee, _note, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await widget.store.admin.save('Të dhënat e dyqanit', (c) {
      (c['shop'] as Json)
        ..['phone'] = normalPhone(_phone.text)
        ..['deliveryFee'] = (parseCents(_fee.text) ?? 0) / 100
        ..['deliveryNote'] = _note.text.trim()
        ..['pickupAddress'] = _address.text.trim();
    });
    if (!mounted) return;
    toast(context, savedText);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: AdminPage(title: 'Dyqani', bottom: SaveButton('Ruaje', _save), children: [
          AdminBox(title: 'Porositë', children: [
            AdminField('Numri për WhatsApp dhe SMS', _phone,
                key: const Key('numri'),
                hint: '044 123 456',
                keyboard: TextInputType.phone,
                check: (v) => v.isEmpty || RegExp(r'^\+\d{10,15}$').hasMatch(normalPhone(v))
                    ? null
                    : 'Shkruaj numrin e plotë, p.sh. 044 123 456'),
            Text('Këtu të vijnë porositë. Numri është publik.', style: type(14, color: muted)),
          ]),
          AdminBox(title: 'Dërgesa', children: [
            AdminField('Çmimi i dërgesës', _fee,
                suffix: '€',
                hint: '0 për falas',
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                check: (v) => v.isEmpty || parseCents(v) != null ? null : 'Shkruaj çmimin, p.sh. 2,00'),
            AdminField('Teksti i dërgesës', _note, hint: 'Dërgesa në gjithë Kosovën'),
            AdminField('Adresa e dyqanit', _address, hint: 'Për ata që e marrin vetë'),
          ]),
        ]),
      );
}

class DiscountEdit extends StatefulWidget {
  const DiscountEdit(this.store, {super.key});
  final Store store;

  @override
  State<DiscountEdit> createState() => _DiscountEditState();
}

class _DiscountEditState extends State<DiscountEdit> {
  String _category = '';
  int _percent = 10;

  Admin get admin => widget.store.admin;
  bool _match(Json p) => _category.isEmpty || p['category'] == _category;

  Future<void> _apply(int? percent) async {
    await admin.save(percent == null ? 'Hoqa zbritjet' : 'Zbritje $percent%', (c) {
      for (final x in (c['products'] as List).cast<Json>().where(_match)) {
        final regular = Product.fromJson(x).regularCents;
        final sale = percent == null ? null : discounted(regular, percent);
        setPrice(x, regular, sale == null || sale <= 0 || sale >= regular ? null : sale);
      }
    });
    if (!mounted) return;
    toast(context, savedText);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final hit = [for (final p in admin.products.where(_match)) Product.fromJson(p)];
    final onSale = hit.where((p) => p.oldCents != null).length;
    return AdminPage(
      title: 'Zbritje',
      bottom: SaveButton(
        'Vendos -$_percent% te ${hit.length} produkte',
        () => hit.isEmpty ? Future.value() : _apply(_percent),
      ),
      children: [
        AdminBox(children: [
          AdminPick(
            'Cilat produkte?',
            _category,
            {'': 'Të gjitha', for (final c in admin.categories) c['id'] as String: c['name'] as String},
            (v) => setState(() => _category = v),
          ),
          Text('Zbritja', style: type(14, w: 700)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final n in const [5, 10, 15, 20, 25, 30, 40, 50])
              ChoiceChip(
                label: Text('-$n%', style: type(15, w: 700, color: n == _percent ? Colors.white : ink)),
                selected: n == _percent,
                showCheckmark: false,
                selectedColor: ink,
                backgroundColor: Colors.white,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _percent = n),
              ),
          ]),
        ]),
        if (hit.isNotEmpty)
          AdminBox(title: 'Si do të duket', children: [
            for (final p in hit.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Expanded(child: Text(keepUnits(p.name), style: type(15))),
                  const SizedBox(width: 10),
                  Text(euro(p.regularCents),
                      style: type(13, color: muted).copyWith(decoration: TextDecoration.lineThrough)),
                  const SizedBox(width: 8),
                  Text(euro(discounted(p.regularCents, _percent)), style: type(15, w: 800, color: sale)),
                ]),
              ),
            Text('Llogaritet nga çmimi i rregullt dhe rrumbullakohet në 10 cent.', style: type(14, color: muted)),
          ]),
        if (onSale > 0)
          SaveButton('Hiqi zbritjet ekzistuese ($onSale)', () => _apply(null), color: tile, textColor: danger),
      ],
    );
  }
}

class _BannerItem {
  _BannerItem(Json b)
      : title = TextEditingController(text: b['title'] as String?),
        text = TextEditingController(text: b['text'] as String?),
        button = TextEditingController(text: b['button'] as String? ?? 'Shiko'),
        image = b['image'] as String? ?? '',
        category = b['category'] as String? ?? '';
  final TextEditingController title, text, button;
  String image, category;

  Json toJson() => {
        'title': title.text.trim(),
        'text': text.text.trim(),
        'button': button.text.trim().isEmpty ? 'Shiko' : button.text.trim(),
        'image': image,
        'category': category,
      };
}

class BannersEdit extends StatefulWidget {
  const BannersEdit(this.store, {super.key});
  final Store store;

  @override
  State<BannersEdit> createState() => _BannersEditState();
}

class _BannersEditState extends State<BannersEdit> {
  final _form = GlobalKey<FormState>();
  Admin get admin => widget.store.admin;
  late final List<_BannerItem> _items = [for (final b in admin.list('banners')) _BannerItem(b)];

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await admin.save('Banerët', (c) => c['banners'] = [for (final b in _items) b.toJson()]);
    if (!mounted) return;
    toast(context, savedText);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final images = {
      ...drawings.map((k, v) => MapEntry(k, 'Vizatimi: $v')),
      for (final p in admin.products)
        if ((p['image'] as String? ?? '').startsWith('https://')) p['image'] as String: 'Fotoja: ${p['name']}',
    };
    return Form(
      key: _form,
      child: AdminPage(title: 'Banerët', bottom: SaveButton('Ruaji', _save), children: [
        for (final (i, b) in _items.indexed)
          AdminBox(key: ObjectKey(b), title: 'Baneri ${i + 1}', children: [
            AdminField('Titulli', b.title, check: (v) => v.isEmpty ? 'Shkruaj titullin' : null),
            AdminField('Teksti', b.text, hint: 'Një fjali e shkurtër'),
            AdminField('Butoni', b.button),
            AdminPick('Fotoja', b.image, images, (v) => setState(() => b.image = v)),
            AdminPick(
              'Kur preket, hap',
              b.category,
              {'': 'Të gjitha veglat', for (final c in admin.categories) c['id'] as String: c['name'] as String},
              (v) => setState(() => b.category = v),
            ),
            BigButton('Hiqe banerin',
                color: tile, textColor: danger, onPressed: () => setState(() => _items.remove(b))),
          ]),
        if (_items.length < 6)
          BigButton('Shto baner',
              color: tile,
              onPressed: () => setState(() => _items.add(_BannerItem({'image': 'trapan'})))),
      ]),
    );
  }
}

class _CategoryItem {
  _CategoryItem(this.id, String name, this.icon) : name = TextEditingController(text: name);
  final String? id;
  final TextEditingController name;
  String icon;
}

class CategoriesEdit extends StatefulWidget {
  const CategoriesEdit(this.store, {super.key});
  final Store store;

  @override
  State<CategoriesEdit> createState() => _CategoriesEditState();
}

class _CategoriesEditState extends State<CategoriesEdit> {
  final _form = GlobalKey<FormState>();
  Admin get admin => widget.store.admin;
  late final List<_CategoryItem> _items = [
    for (final c in admin.categories)
      _CategoryItem(c['id'] as String, c['name'] as String, c['icon'] as String? ?? 'cekic'),
  ];

  void _remove(_CategoryItem c) {
    final used = admin.products.where((p) => p['category'] == c.id).length;
    if (used > 0) return toast(context, 'Këtu janë $used produkte. Kaloji te një kategori tjetër, pastaj fshije.');
    if (_items.length == 1) return toast(context, 'Duhet të mbetet së paku një kategori.');
    setState(() => _items.remove(c));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final taken = [for (final c in _items) c.id].whereType<String>().toList();
    final list = <Json>[];
    for (final c in _items) {
      final name = c.name.text.trim();
      final id = c.id ?? newId(name, taken);
      taken.add(id);
      list.add({'id': id, 'name': name, 'icon': c.icon});
    }
    await admin.save('Kategoritë', (c) => c['categories'] = list);
    if (!mounted) return;
    toast(context, savedText);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: AdminPage(title: 'Kategoritë', bottom: SaveButton('Ruaji', _save), children: [
          for (final c in _items)
            AdminBox(key: ObjectKey(c), children: [
              AdminField('Emri', c.name, check: (v) => v.isEmpty ? 'Shkruaj emrin' : null),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ToolTile(c.icon, box: 72, size: 56),
                const SizedBox(width: 12),
                Expanded(child: AdminPick('Ikona', c.icon, drawings, (v) => setState(() => c.icon = v))),
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: IconButton(
                    tooltip: 'Fshije kategorinë',
                    icon: const Icon(Icons.delete_outline, color: danger),
                    onPressed: () => _remove(c),
                  ),
                ),
              ]),
            ]),
          BigButton('Shto kategori',
              color: tile, onPressed: () => setState(() => _items.add(_CategoryItem(null, '', 'cekic')))),
        ]),
      );
}
