import 'package:flutter/material.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class LightTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: WarnaAplikasi.primary,
        secondary: WarnaAplikasi.primaryLight,
        surfaceBright: WarnaAplikasi.backgroundLight,
        surface: WarnaAplikasi.white,
        onSurface: WarnaAplikasi.grey800,
      ),
      scaffoldBackgroundColor: WarnaAplikasi.backgroundLight,
      appBarTheme: AppBarTheme(
        backgroundColor: WarnaAplikasi.primary,
        foregroundColor: WarnaAplikasi.white,
        elevation: 2,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      cardTheme: CardThemeData(
        color: WarnaAplikasi.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        shadowColor: WarnaAplikasi.primary.withValues(alpha: 0.1),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: WarnaAplikasi.white,
      ),
      dividerTheme: DividerThemeData(
        color: WarnaAplikasi.grey300,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
