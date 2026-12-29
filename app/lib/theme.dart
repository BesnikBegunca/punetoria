import 'package:flutter/material.dart';

const blue = Color(0xFF2145C4);
const blueDark = Color(0xFF16318F);
const yellow = Color(0xFFFFB81C);
const ink = Color(0xFF141B2D);
const inkSoft = Color(0xFF353F54);
const muted = Color(0xFF4A5468);
const ground = Color(0xFFF3F5FA);
const tile = Color(0xFFDFE6F6);
const line = Color(0xFFCDD5E4);
const fieldLine = Color(0xFFC5CDDD);
const danger = Color(0xFFB3261E);

/// Archivo është font variabël: pesha dhe gjerësia caktohen këtu.
TextStyle type(double size, {double w = 400, double wide = 100, Color color = ink, double? height}) => TextStyle(
      fontFamily: 'Archivo',
      fontSize: size,
      height: height,
      color: color,
      fontVariations: [FontVariation('wght', w), FontVariation('wdth', wide)],
    );

TextStyle get titleStyle => type(27, w: 800, wide: 118, height: 1.1);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'Archivo',
      scaffoldBackgroundColor: ground,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue, surface: ground, error: danger),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: type(16, color: const Color(0xFF5B6579)),
        errorStyle: type(13, w: 600, color: danger),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: _border(fieldLine, 1.5),
        focusedBorder: _border(blue, 2),
        errorBorder: _border(danger, 1.5),
        focusedErrorBorder: _border(danger, 2),
      ),
    );

OutlineInputBorder _border(Color c, double w) =>
    OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c, width: w));
