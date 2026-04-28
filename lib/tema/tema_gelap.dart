import 'package:flutter/material.dart';
import 'package:projectuas2/tema/warna_aplikasi.dart';

class DarkTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: WarnaAplikasi.primaryLight,
        secondary: WarnaAplikasi.primary,
        surfaceBright: WarnaAplikasi.backgroundDark,
        surface: const Color(0xFF1E1E1E),
        onSurface: WarnaAplikasi.grey200,
      ),
      scaffoldBackgroundColor: WarnaAplikasi.backgroundDark,
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 2,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF252525),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        shadowColor: Colors.black.withValues(alpha: 0.3),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: const Color(0xFF252525),
      ),
      dividerTheme: DividerThemeData(
        color: WarnaAplikasi.grey700,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
