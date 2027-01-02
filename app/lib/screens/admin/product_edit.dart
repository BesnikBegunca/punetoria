import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../admin.dart';
import '../../models.dart';
import '../../photo.dart';
import '../../store.dart';
import '../../theme.dart';
import '../../widgets.dart';
import 'common.dart';

class _Spec {
  _Spec([String name = '', String value = ''])
      : name = TextEditingController(text: name),
        value = TextEditingController(text: value);
  final TextEditingController name, value;

  void dispose() {
    name.dispose();
    value.dispose();
  }
}

/// Shto ose ndrysho një produkt. Fotot e reja ngarkohen vetëm kur shtypet Ruaje.
class ProductEdit extends StatefulWidget {
  const ProductEdit(this.store, {super.key, this.product});
  final Store store;
  final Product? product;

  @override
  State<ProductEdit> createState() => _ProductEditState();
}

class _ProductEditState extends State<ProductEdit> {
  static const _maxPhotos = 6;
  final _form = GlobalKey<FormState>();

  Product? get p => widget.product;
  Admin get admin => widget.store.admin;

  late final _name = TextEditingController(text: p?.name);
  late final _regular = TextEditingController(text: p == null ? '' : centsInput(p!.regularCents));
  late final _sale = TextEditingController(text: p?.oldCents == null ? '' : centsInput(p!.cents));
  late final _about = TextEditingController(text: p?.description);
  late final List<_Spec> _specs = [for (final (n, v) in p?.specs ?? const <(String, String)>[]) _Spec(n, v)];

  /// Adresë (String) për fotot e ngarkuara, bajte (Uint8List) për të rejat.
  late final List<Object> _photos = [if (p != null && p!.hasPhoto) ...p!.photos];
  late String _category = p?.category ?? (admin.categories.isEmpty ? '' : admin.categories.first['id'] as String);
  late bool _isNew = p?.isNew ?? true;
  late bool _hidden = p?.hidden ?? false;
  bool _dirty = false;
  bool _reading = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _regular, _sale, _about]) {
      c.addListener(_touch);
    }
  }

  void _touch() => _dirty = true;

  @override
  void dispose() {
    for (final c in [_name, _regular, _sale, _about]) {
      c.dispose();
    }
    for (final s in _specs) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _addPhotos(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final files = source == ImageSource.camera
          ? [
              await picker.pickImage(
                  source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 92, requestFullMetadata: false)
            ]
          : await picker.pickMultiImage(
              maxWidth: 1600, maxHeight: 1600, imageQuality: 92, requestFullMetadata: false);
      if (!mounted) return;
      setState(() => _reading = true);
      for (final f in files) {
        if (f == null || _photos.length >= _maxPhotos) continue;
        final clean = await cleanPhoto(await f.readAsBytes());
        if (!mounted) return;
        if (clean == null) {
          toast(context, 'Kjo foto nuk u lexua. Provo një tjetër.');
          continue;
        }
        setState(() {
          _photos.add(clean);
          _dirty = true;
        });
      }
    } on PlatformException catch (e) {
      debugPrint('Foto: $e');
      if (mounted) toast(context, 'Lejo kamerën dhe fotot te Settings → MegaTools.');
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  void _pickSource() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.white,
        builder: (sheet) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 8),
            for (final (icon, text, source) in const [
              (Icons.photo_library_outlined, 'Zgjidh nga fotot', ImageSource.gallery),
              (Icons.photo_camera_outlined, 'Bëj foto', ImageSource.camera),
            ])
              ListTile(
                leading: Icon(icon, color: ink),
                title: Text(text, style: type(16, w: 600)),
                onTap: () {
                  Navigator.pop(sheet);
                  _addPhotos(source);
                },
              ),
          ]),
        ),
      );

  void _photoMenu(int i) => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.white,
        builder: (sheet) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 8),
            if (i > 0)
              ListTile(
                leading: const Icon(Icons.star_outline, color: ink),
                title: Text('Bëje foton kryesore', style: type(16, w: 600)),
                onTap: () {
                  Navigator.pop(sheet);
                  setState(() {
                    _photos.insert(0, _photos.removeAt(i));
                    _dirty = true;
                  });
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: danger),
              title: Text('Hiqe foton', style: type(16, w: 600, color: danger)),
              onTap: () {
                Navigator.pop(sheet);
                setState(() {
                  _photos.removeAt(i);
                  _dirty = true;
                });
              },
            ),
          ]),
        ),
      );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      return toast(context, 'Plotëso fushat me të kuqe.');
    }
    final name = _name.text.trim();
    final regular = parseCents(_regular.text)!;
    final sale = parseCents(_sale.text);
    final id = p?.id ?? newId(name, [for (final x in admin.products) x['id'] as String]);
    for (var i = 0; i < _photos.length; i++) {
      final photo = _photos[i];
      // Nëse ruajtja dështon më vonë, fotoja e ngarkuar nuk ngarkohet dy herë.
      if (photo is Uint8List) _photos[i] = await admin.uploadPhoto(photo, id);
    }
    final urls = _photos.cast<String>();
    await admin.save(p == null ? 'Produkt i ri: $name' : 'Ndryshova: $name', (c) {
      final list = c['products'] as List;
      var item = list.cast<Json>().where((x) => x['id'] == id).firstOrNull;
      if (item == null) {
        item = {'id': id};
        list.insert(0, item);
      }
      item['category'] = _category;
      item['name'] = name;
      setPrice(item, regular, sale);
      if (urls.isNotEmpty) {
        item['image'] = urls.first;
        item['images'] = [...urls];
      } else {
        item.remove('images');
        if (item['image'] is! String || (item['image'] as String).startsWith('https://')) item['image'] = '';
      }
      item['description'] = _about.text.trim();
      item['specs'] = [
        for (final s in _specs)
          if (s.name.text.trim().isNotEmpty && s.value.text.trim().isNotEmpty)
            {'name': s.name.text.trim(), 'value': s.value.text.trim()},
      ];
      _isNew ? item['new'] = true : item.remove('new');
      _hidden ? item['hidden'] = true : item.remove('hidden');
    });
    _close();
  }

  Future<void> _delete() async {
    if (!await confirm(context, 'Ta fshish produktin?', '“${p!.name}” hiqet nga dyqani për të gjithë.', 'Fshije')) {
      return;
    }
    await admin.save('Fshiva: ${p!.name}', (c) {
      (c['products'] as List).removeWhere((x) => (x as Json)['id'] == p!.id);
    });
    _close();
  }

  void _close() {
    if (!mounted) return;
    _dirty = false;
    toast(context, savedText);
    Navigator.of(context).pop();
  }

  Future<void> _leave() async {
    if (_dirty &&
        !await confirm(context, 'Të dalësh pa ruajtur?', 'Ndryshimet te ky produkt humbin.', 'Dil pa ruajtur')) {
      return;
    }
    if (!mounted) return;
    _dirty = false;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: Form(
          key: _form,
          child: AdminPage(
            title: p == null ? 'Produkt i ri' : 'Ndrysho produktin',
            bottom: SaveButton('Ruaje', _save),
            children: [
              AdminBox(title: 'Fotot', children: [
                SizedBox(
                  height: 112,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final (i, photo) in _photos.indexed) _thumb(i, photo),
                    if (_photos.length < _maxPhotos) _addTile(),
                  ]),
                ),
                const SizedBox(height: 8),
                Text('Deri në $_maxPhotos foto. Më së miri duken me sfond të bardhë.', style: type(14, color: muted)),
              ]),
              AdminBox(title: 'Çmimi', children: [PriceFields(_regular, _sale)]),
              AdminBox(title: 'Produkti', children: [
                AdminField('Emri', _name,
                    key: const Key('emri'),
                    hint: 'p.sh. Trapan me bateri 18 V',
                    check: (v) => v.length < 2 ? 'Shkruaj emrin e produktit' : null),
                AdminPick(
                  'Kategoria',
                  _category,
                  {for (final c in admin.categories) c['id'] as String: c['name'] as String},
                  (v) => setState(() {
                    _category = v;
                    _dirty = true;
                  }),
                ),
                AdminField('Përshkrimi', _about, lines: 3, hint: 'Për çka përdoret, çka ka në kuti…'),
              ]),
              AdminBox(title: 'Të dhënat teknike', children: [
                for (final s in _specs) _specRow(s),
                BigButton('Shto rresht',
                    color: tile,
                    onPressed: () => setState(() {
                          _specs.add(_Spec());
                          _dirty = true;
                        })),
              ]),
              AdminBox(children: [
                AdminSwitch('Produkt i ri', 'Merr shenjën “Risi”', _isNew, (v) {
                  setState(() {
                    _isNew = v;
                    _dirty = true;
                  });
                }),
                AdminSwitch('Fshihe nga dyqani', 'P.sh. kur nuk ke më në depo', _hidden, (v) {
                  setState(() {
                    _hidden = v;
                    _dirty = true;
                  });
                }),
              ]),
              if (p != null) SaveButton('Fshije produktin', _delete, color: tile, textColor: danger),
            ],
          ),
        ),
      );

  Widget _thumb(int i, Object photo) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Semantics(
          button: true,
          label: 'Foto ${i + 1}${i == 0 ? ', kryesore' : ''}',
          child: GestureDetector(
            onTap: () => _photoMenu(i),
            child: Container(
              width: 112,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: i == 0 ? ink : line, width: i == 0 ? 2 : 1),
              ),
              child: Stack(children: [
                Positioned.fill(
                  child: photo is Uint8List
                      ? Image.memory(photo, fit: BoxFit.contain)
                      : ToolImage(photo as String, size: 112),
                ),
                if (i == 0) const Positioned(left: 6, bottom: 6, child: Tag('Kryesore', color: ink)),
              ]),
            ),
          ),
        ),
      );

  Widget _addTile() => Semantics(
        button: true,
        child: Material(
          color: ground,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), side: const BorderSide(color: fieldLine, width: 1.5)),
          child: InkWell(
            key: const Key('shto-foto'),
            borderRadius: BorderRadius.circular(12),
            onTap: _reading ? null : _pickSource,
            child: SizedBox(
              width: 112,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (_reading)
                  const SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 3, color: ink))
                else
                  const Icon(Icons.add_a_photo_outlined, size: 28, color: ink),
                const SizedBox(height: 6),
                Text('Shto foto', style: type(14, w: 700)),
              ]),
            ),
          ),
        ),
      );

  Widget _specRow(_Spec s) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Expanded(child: _specField(s.name, 'Fuqia')),
          const SizedBox(width: 8),
          Expanded(child: _specField(s.value, '900 W')),
          IconButton(
            tooltip: 'Hiq rreshtin',
            icon: const Icon(Icons.close, color: muted),
            onPressed: () => setState(() {
              _specs.remove(s);
              _dirty = true;
            }),
          ),
        ]),
      );

  Widget _specField(TextEditingController c, String hint) => TextField(
        controller: c,
        onChanged: (_) => _touch(),
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: type(15),
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
      );
}
