import 'package:flutter/material.dart';
import 'package:picassowaiter/utils/prefs.dart';

/// ArariX palette. Workstation JSON may override hex keys `waiter_mobile_*`.
class WaiterColors {
  static const fallbackDark = Color(0xFF0E3A32);
  static const fallbackGreen = Color(0xFF1FA34A);
  static const fallbackBright = Color(0xFF3DDC84);
  static const mint = Color(0xFFE7F6EC);
  static const mintDeep = Color(0xFF146B3A);
  static const ink = Color(0xFF16302A);
  static const bill = Color(0xFFF8E7B0);
  static const reserved = Color(0xFFE4DDF5);
  static const cream = Color(0xFFF8E6C0);
  static const surface = Color(0xFFF3F6F4);
  static const card = Colors.white;

  static Color get primaryDark =>
      _hex(Prefs.config['waiter_mobile_primary_dark'], fallbackDark);

  static Color get primary =>
      _hex(Prefs.config['waiter_mobile_primary'], fallbackGreen);

  static Color get accent =>
      _hex(Prefs.config['waiter_mobile_accent'], fallbackBright);

  static String get brandName {
    final n = '${Prefs.config['waiter_mobile_name'] ?? ''}'.trim();
    return n.isEmpty ? 'ArariX' : n;
  }

  static LinearGradient get header => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [primaryDark, primary, accent],
      );

  static LinearGradient get button => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [primaryDark, primary],
      );

  static Color _hex(dynamic raw, Color fallback) {
    final s = '$raw'.trim();
    if (s.isEmpty || s == 'null') return fallback;
    var hex = s.startsWith('#') ? s.substring(1) : s;
    if (hex.length == 6) hex = 'FF$hex';
    if (hex.length != 8) return fallback;
    final v = int.tryParse(hex, radix: 16);
    if (v == null) return fallback;
    return Color(v);
  }
}
