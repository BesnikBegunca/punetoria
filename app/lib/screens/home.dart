import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'admin/login.dart';
import 'favorites.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final catalog = store.catalog;
    return Column(children: [
      _Header(store),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 16, bottom: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (catalog.banners.isNotEmpty) _Banners(store),
            const SizedBox(height: 20),
            _Categories(store),
            const SizedBox(height: 20),
            _Promises(catalog.shop),
            if (catalog.onSale.isNotEmpty) ...[
              const _SectionTitle('Në ofertë'),
              ProductRow(store, catalog.onSale),
            ],
            for (final c in catalog.categories)
              if (catalog.inCategory(c.id).isNotEmpty) ...[
                _SectionTitle(c.name, onAll: () => store.openTools(category: c.id)),
                ProductRow(store, catalog.inCategory(c.id)),
              ],
          ]),
        ),
      ),
    ]);
  }
}

class _Header extends StatelessWidget {
  const _Header(this.store);
  final Store store;

  @override
  Widget build(BuildContext context) => YellowHeader(
        child: Column(children: [
          Row(children: [
            SvgPicture.asset('assets/logo.svg', height: 30, excludeFromSemantics: true),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                label: 'MegaTools',
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('MEGATOOLS', style: type(21, w: 800, wide: 112, height: 1.1)),
                ),
              ),
            ),
            if (store.admin.signedIn)
              IconButton(
                tooltip: 'Paneli i dyqanit',
                onPressed: () => openAdmin(context, store),
                icon: const Icon(Icons.storefront_outlined, color: ink, size: 26),
              ),
            IconButton(
              tooltip: 'Të preferuarat',
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => FavoritesScreen(store))),
              icon: Badge(
                isLabelVisible: store.favorites.isNotEmpty,
                backgroundColor: ink,
                label: Text('${store.favorites.length}', style: type(12, w: 800, color: Colors.white)),
                child: const Icon(Icons.favorite_border, color: ink, size: 26),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => store.openTools(search: true),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  const Icon(Icons.search, size: 22, color: ink),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Kërko në të gjitha veglat', style: type(15, color: muted))),
                ]),
              ),
            ),
          ),
        ]),
      );
}

class _Banners extends StatefulWidget {
  const _Banners(this.store);
  final Store store;

  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  final _pages = PageController(viewportFraction: .92);
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.store.catalog.banners;
    return Column(children: [
      SizedBox(
        height: 88 + MediaQuery.textScalerOf(context).scale(92),
        child: PageView.builder(
          controller: _pages,
          itemCount: banners.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: _BannerCard(banners[i], dark: i.isEven, onTap: () {
              final c = banners[i].category;
              widget.store.openTools(category: c.isEmpty ? null : c);
            }),
          ),
        ),
      ),
      const SizedBox(height: 10),
      ExcludeSemantics(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < banners.length; i++)
            Container(
              width: i == _page ? 20 : 7,
              height: 7,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(color: i == _page ? ink : fieldLine, borderRadius: BorderRadius.circular(4)),
            ),
        ]),
      ),
    ]);
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard(this.b, {required this.dark, required this.onTap});
  final PromoBanner b;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : ink;
    return Material(
      color: dark ? ink : yellow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(children: [
          // Dadoja e logos, e madhe, prapa veglës.
          Positioned(
            right: -34,
            top: -20,
            bottom: -20,
            child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: _Nut(dark ? yellow : Colors.white))),
          ),
          Positioned(right: 14, top: 0, bottom: 0, child: Center(child: ToolImage(b.image, size: 122))),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 176, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(b.title, maxLines: 3, style: type(20, w: 800, wide: 102, height: 1.12, color: fg)),
              const SizedBox(height: 6),
              Expanded(
                child: Text(b.text,
                    overflow: TextOverflow.fade, style: type(13.5, height: 1.3, color: dark ? const Color(0xFFD6D6D2) : ink)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: dark ? yellow : ink, borderRadius: BorderRadius.circular(8)),
                child: Text(b.button, style: type(13, w: 800, color: dark ? ink : Colors.white)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Nut extends CustomPainter {
  const _Nut(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * .5, 0)
        ..lineTo(w * .933, h * .25)
        ..lineTo(w * .933, h * .75)
        ..lineTo(w * .5, h)
        ..lineTo(w * .067, h * .75)
        ..lineTo(w * .067, h * .25)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Nut old) => old.color != color;
}

class _Categories extends StatelessWidget {
  const _Categories(this.store);
  final Store store;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final c in store.catalog.categories)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => store.openTools(category: c.id),
              child: SizedBox(
                width: 92,
                child: Column(children: [
                  Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: line)),
                    child: ToolImage(c.icon, size: 46),
                  ),
                  const SizedBox(height: 6),
                  Text(c.name, textAlign: TextAlign.center, style: type(13, w: 600, height: 1.2)),
                ]),
              ),
            ),
        ]),
      );
}

/// Çka i ofron dyqani blerësit; vetëm gjëra që aplikacioni i bën vërtet.
class _Promises extends StatelessWidget {
  const _Promises(this.shop);
  final Shop shop;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
            color: Colors.white, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          if (shop.deliveryNote.isNotEmpty) _row(Icons.local_shipping_outlined, shop.deliveryNote),
          _row(Icons.payments_outlined, 'Paguan para në dorë'),
          _row(Icons.chat_outlined, 'Porosit me WhatsApp ose SMS'),
        ]),
      );

  Widget _row(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Icon(icon, size: 22, color: ink),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: type(14, w: 600))),
        ]),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.onAll});
  final String text;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 6, 6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(children: [
            Expanded(
              child: Semantics(header: true, child: Text(text, style: type(19, w: 800, wide: 106, height: 1.15))),
            ),
            if (onAll != null)
              TextButton(
                onPressed: onAll,
                child: Text('Shiko të gjitha',
                    style: type(14, w: 700).copyWith(decoration: TextDecoration.underline)),
              ),
          ]),
        ),
      );
}
