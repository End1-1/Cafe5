import 'package:flutter/material.dart';

/// Strict rectangular UI — no rounded corners.
class AppTheme {
  static const Color ink = Color(0xFF111111);
  static const Color border = Color(0xFF222222);
  static const Color muted = Color(0xFF666666);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color accent = Color(0xFF0A5C6B);

  static const Color statusAccepted = Color(0xFF1E4D8C);
  static const Color statusCooking = Color(0xFFB8860B);
  static const Color statusReady = Color(0xFF1B7A3D);
  static const Color statusServed = Color(0xFF444444);

  static ThemeData light() {
    const zero = BorderRadius.zero;
    final shape = RoundedRectangleBorder(
      borderRadius: zero,
      side: const BorderSide(color: border, width: 1),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.light,
        primary: accent,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: ink,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: ink,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
        shape: Border(bottom: BorderSide(color: border, width: 1)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: shape,
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 1),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: zero),
        enabledBorder: OutlineInputBorder(
          borderRadius: zero,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: zero,
          borderSide: BorderSide(color: accent, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: zero),
        side: const BorderSide(color: border, width: 1.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: accent,
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: zero),
          minimumSize: const Size(48, 48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: border),
          shape: const RoundedRectangleBorder(borderRadius: zero),
          minimumSize: const Size(48, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          shape: const RoundedRectangleBorder(borderRadius: zero),
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: Colors.white,
        shape: shape,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: zero),
      ),
      listTileTheme: const ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: zero),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }

  static Color statusColor(int status) {
    switch (status) {
      case 2:
        return statusCooking;
      case 3:
        return statusReady;
      case 4:
        return statusServed;
      case 1:
      default:
        return statusAccepted;
    }
  }
}
