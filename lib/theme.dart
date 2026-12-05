import 'package:flutter/material.dart';

class PawTheme {
  static const cream = Color(0xFFFFF0BC);
  static const yellow = Color(0xFFFFC83D);
  static const violet = Color(0xFF5033C8);
  static const pink = Color(0xFFF476B7);
  static const mint = Color(0xFF80E3BF);
  static const ink = Color(0xFF30213D);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: violet).copyWith(
      primary: violet,
      onPrimary: Colors.white,
      secondary: pink,
      onSecondary: ink,
      tertiary: mint,
      onTertiary: ink,
      surface: cream,
      onSurface: ink,
    ),
    scaffoldBackgroundColor: cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: ink,
      centerTitle: false,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: cream,
      indicatorColor: yellow,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: violet,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
  );
}
