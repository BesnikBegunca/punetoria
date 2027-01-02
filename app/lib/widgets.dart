import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'models.dart';
import 'screens/product.dart';
import 'store.dart';
import 'theme.dart';

/// Vizatimi i veglës, ose foto kur katalogu ka një adresë https.
class ToolImage extends StatelessWidget {
  const ToolImage(this.image, {super.key, required this.size, this.width});
  final String image;
  final double size;

  /// Fotot mund të jenë më të gjera se vizatimet.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox.square(dimension: size, child: Icon(Icons.handyman, size: size * .5, color: fieldLine));
    if (image.startsWith('https://')) {
      Widget photo(String url, Widget Function() failed) => Image.network(url,
          width: width ?? size,
          height: size,
          fit: BoxFit.contain,
          cacheHeight: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => failed());
      // Repoja mund të riemërtohet; fotot gjenden nën njërin nga dy emrat.
      final other = image.contains('/punetoria/')
          ? image.replaceFirst('/punetoria/', '/megatools/')
          : image.replaceFirst('/megatools/', '/punetoria/');
      return photo(image, () => other == image ? fallback : photo(other, () => fallback));
    }
    if (image.isEmpty) return fallback;
    return SvgPicture.asset('assets/vegla/$image.svg',
        width: size, height: size, excludeFromSemantics: true, errorBuilder: (_, __, ___) => fallback);
  }
}

/// Katrori i hirtë me vegël, për lista.
class ToolTile extends StatelessWidget {
  const ToolTile(this.image, {super.key, required this.box, required this.size, this.radius = 12});
  final String image;
  final double box, size, radius;

  @override
  Widget build(BuildContext context) => Container(
        width: box,
        height: box,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: ground, borderRadius: BorderRadius.circular(radius)),
        child: ToolImage(image, size: size),
      );
}

/// Shiriti i verdhë lart, edhe nën orën e telefonit.
class YellowHeader extends StatelessWidget {
  const YellowHeader({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        color: yellow,
        padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 16, 14),
        child: child,
      );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: YellowHeader(child: Semantics(header: true, child: Text(text, style: titleStyle))),
      );
}

class HeartButton extends StatelessWidget {
  const HeartButton(this.store, this.p, {super.key});
  final Store store;
  final Product p;

  @override
  Widget build(BuildContext context) {
    final on = store.isFavorite(p.id);
    return IconButton(
      tooltip: on ? 'Hiq nga të preferuarat: ${p.name}' : 'Ruaj te të preferuarat: ${p.name}',
      onPressed: () {
        HapticFeedback.selectionClick();
        store.toggleFavorite(p.id);
      },
      icon: Icon(on ? Icons.favorite : Icons.favorite_border, size: 22, color: on ? sale : ink),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, required this.color, this.textColor = Colors.white});
  final String text;
  final Color color, textColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
        child: Text(text, style: type(12, w: 800, color: textColor)),
      );
}

/// Çmimi, dhe çmimi i vjetër i vijëzuar kur ka zbritje.
class PriceText extends StatelessWidget {
  const PriceText(this.p, {super.key, this.size = 18});
  final Product p;
  final double size;

  @override
  Widget build(BuildContext context) {
    final old = p.oldCents;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text(euro(p.cents), style: type(size, w: 800, color: old == null ? ink : sale)),
        if (old != null) ...[
          const SizedBox(width: 6),
          Text(euro(old),
              semanticsLabel: 'më parë ${euro(old)}',
              style: type(size * .72, color: muted).copyWith(decoration: TextDecoration.lineThrough)),
        ],
      ]),
    );
  }
}

/// Kartela e produktit: foto, zemra, çmimi dhe butoni i shportës.
class ProductCard extends StatelessWidget {
  const ProductCard(this.store, this.p, {super.key});
  final Store store;
  final Product p;

  static double heightOf(BuildContext context) => 132 + 10 + MediaQuery.textScalerOf(context).scale(64) + 6 + 10 + 44 + 14;

  @override
  Widget build(BuildContext context) {
    final n = store.count(p.id);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: line)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('vegla-${p.id}'),
        onTap: () => openProduct(context, store, p),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: 132,
            child: Stack(children: [
              Center(child: p.hasPhoto ? ToolImage(p.image, size: 128, width: 220) : ToolImage(p.image, size: 104)),
              Positioned(top: 0, right: 0, child: HeartButton(store, p)),
              Positioned(
                top: 10,
                left: 10,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (p.discount != null) Tag('-${p.discount}%', color: sale),
                  if (p.discount != null && p.isNew) const SizedBox(height: 4),
                  if (p.isNew) const Tag('Risi', color: ink),
                ]),
              ),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: Text(keepUnits(p.name),
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: type(14, w: 500, height: 1.3)),
                ),
                PriceText(p),
                const SizedBox(height: 10),
                SizedBox(
                  height: 44,
                  child: n == 0
                      ? FilledButton(
                          key: Key('shto-${p.id}'),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            store.add(p.id);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: yellow,
                            foregroundColor: ink,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: FittedBox(child: Text('Shto në shportë', style: type(14, w: 700))),
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(color: tile, borderRadius: BorderRadius.circular(10)),
                          child: Center(
                            child: CountStepper(name: p.name, value: n, onChanged: (v) => store.setCount(p.id, v)),
                          ),
                        ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Rresht produktesh që lëviz anash.
class ProductRow extends StatelessWidget {
  const ProductRow(this.store, this.products, {super.key});
  final Store store;
  final List<Product> products;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: ProductCard.heightOf(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) => SizedBox(width: 168, child: ProductCard(store, products[i])),
        ),
      );
}

class ProductGrid extends StatelessWidget {
  const ProductGrid(this.store, this.products, {super.key});
  final Store store;
  final List<Product> products;

  @override
  Widget build(BuildContext context) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: ProductCard.heightOf(context),
          ),
          delegate: SliverChildListDelegate([for (final p in products) ProductCard(store, p)]),
        ),
      );
}

class BigButton extends StatelessWidget {
  const BigButton(this.label, {super.key, required this.onPressed, this.color = yellow, this.textColor = ink});
  final String label;
  final VoidCallback? onPressed;
  final Color color, textColor;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: color,
          foregroundColor: textColor,
          disabledBackgroundColor: tile,
          disabledForegroundColor: muted,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label,
            textAlign: TextAlign.center, style: type(16, w: 800, color: onPressed == null ? muted : textColor)),
      );
}

/// Zvogëlo ose shto sasinë.
class CountStepper extends StatelessWidget {
  const CountStepper({super.key, required this.name, required this.value, required this.onChanged, this.min = 0});
  final String name;
  final int value, min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, String tip, VoidCallback? f) => IconButton(
        onPressed: f, icon: Icon(icon, size: 20, color: f == null ? fieldLine : ink), tooltip: '$tip: $name');
    return Row(mainAxisSize: MainAxisSize.min, children: [
      button(Icons.remove, 'Hiq një', value > min ? () => onChanged(value - 1) : null),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 22),
        child: Text('$value', textAlign: TextAlign.center, style: type(16, w: 800)),
      ),
      button(Icons.add, 'Shto një', value < 99 ? () => onChanged(value + 1) : null),
    ]);
  }
}

class ValueRow extends StatelessWidget {
  const ValueRow(this.label, this.value, {super.key, this.total = false});
  final String label, value;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final s = total ? type(20, w: 800) : type(15, color: muted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [Expanded(child: Text(label, style: s)), Text(value, style: s)]),
    );
  }
}

/// Paneli i bardhë poshtë me totalin dhe butonin.
class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.children, this.safeBottom = false});
  final List<Widget> children;
  final bool safeBottom;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: line))),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: SafeArea(
          top: false,
          bottom: safeBottom,
          child: Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      );
}

class BackSquare extends StatelessWidget {
  const BackSquare({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Kthehu',
        // maybePop: te produkti pyetet para se të humbin ndryshimet.
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: ink),
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: fieldLine, width: 1.5),
          ),
        ),
      );
}
