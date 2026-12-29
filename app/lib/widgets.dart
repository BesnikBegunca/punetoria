import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

/// Vizatimi i veglës, ose foto kur katalogu ka një adresë https.
class ToolImage extends StatelessWidget {
  const ToolImage(this.image, {super.key, required this.size, this.shadowOnly = false});

  final String image;
  final double size;

  /// Vetëm hija që mbetet në mur kur vegla merret.
  final bool shadowOnly;

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox.square(
      dimension: size,
      child: Icon(Icons.handyman, size: size * .6, color: shadowOnly ? blueDark : Colors.white),
    );
    if (image.startsWith('https://')) {
      return Opacity(
        opacity: shadowOnly ? .3 : 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(image,
              width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback),
        ),
      );
    }
    if (image.isEmpty) return fallback;
    return SvgPicture.asset(
      'assets/vegla/$image.svg',
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: shadowOnly ? const ColorFilter.mode(Color(0xFF122777), BlendMode.srcIn) : null,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

/// Muri me vrima ku varen veglat.
class Pegboard extends StatelessWidget {
  const Pegboard({
    super.key,
    required this.child,
    this.radius = 14,
    this.gap = 18,
    this.hole = 2,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double radius, gap, hole;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(painter: _Holes(gap, hole), child: Padding(padding: padding, child: child)),
      );
}

class _Holes extends CustomPainter {
  const _Holes(this.gap, this.hole);
  final double gap, hole;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = blue);
    final p = Paint()..color = blueDark;
    for (var x = gap / 2; x < size.width; x += gap) {
      for (var y = gap / 2; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), hole, p);
      }
    }
  }

  @override
  bool shouldRepaint(_Holes old) => old.gap != gap || old.hole != hole;
}

/// Një vegël e varur në mur me etiketë poshtë.
class HangingTool extends StatelessWidget {
  const HangingTool(this.image, this.tag, {super.key, this.size = 94, this.taken = false});
  final String image, tag;
  final double size;
  final bool taken;

  @override
  Widget build(BuildContext context) => Column(children: [
        ToolImage(image, size: size, shadowOnly: taken),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: taken ? blueDark : Colors.white, borderRadius: BorderRadius.circular(4)),
          child: Text(tag, style: type(13, w: 800, color: taken ? Colors.white : ink)),
        ),
      ]);
}

/// Katrori blu me vegël, për lista.
class ToolTile extends StatelessWidget {
  const ToolTile(this.image, {super.key, required this.box, required this.size, this.radius = 12});
  final String image;
  final double box, size, radius;

  @override
  Widget build(BuildContext context) => Container(
        width: box,
        height: box,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(radius)),
        child: ToolImage(image, size: size),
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
        onPressed: () => Navigator.of(context).pop(),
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
