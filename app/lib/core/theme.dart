import 'package:flutter/material.dart';

/// Colours used by the highlight, kept together so they're easy to change.
class AppColors {
  AppColors._();

  static const Color seed = Color(0xFF2F5BEA);

  /// Background and border of a highlighted (active, 5+ years) employee.
  static const Color highlightFill = Color(0xFFE7F6EC);
  static const Color highlightBorder = Color(0xFF1E8E4E);

  /// Text and icons on the highlight; dark enough to read on the fill.
  static const Color highlightInk = Color(0xFF14663A);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.seed);
  return ThemeData(colorScheme: scheme);
}
