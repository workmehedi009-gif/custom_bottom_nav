import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF07060F);
  static const card = Color(0xFF17143A);
  static const cardEdge = Color(0xFF211D52);
  static const tile = Color(0xFF2A2750);
  static const tileEdge = Color(0xFF3B3770);
  static const accent = Color(0xFF9D8CFF);
  static const error = Color(0xFFFF5C7A);
  static const muted = Color(0xFF9A98B8);
}

class AppTheme {
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(primary: AppColors.accent),
      );
}
