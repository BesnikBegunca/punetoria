import 'package:flutter/material.dart';

/// Ngjyrat e logos: e verdhë, e zezë dhe e bardhë.
const yellow = Color(0xFFFFC61C);
const ink = Color(0xFF121214);
const inkSoft = Color(0xFF3C3C42);
const muted = Color(0xFF5F5F67);
const ground = Color(0xFFF5F5F3);
const tile = Color(0xFFEDEDEA);
const line = Color(0xFFE2E2DE);
const fieldLine = Color(0xFFC9C9C4);
const sale = Color(0xFFC62828);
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
      colorScheme: ColorScheme.fromSeed(seedColor: yellow, primary: ink, surface: ground, error: danger),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: type(16, color: const Color(0xFF5F5F67)),
        errorStyle: type(13, w: 600, color: danger),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: _border(fieldLine, 1.5),
        focusedBorder: _border(ink, 2),
        errorBorder: _border(danger, 1.5),
        focusedErrorBorder: _border(danger, 2),
      ),
    );

OutlineInputBorder _border(Color c, double w) =>
    OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c, width: w));
