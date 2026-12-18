import 'package:flutter/material.dart';
import 'package:picassowaiter/utils/prefs.dart';

/// UI language of the waiter app. hy / ru / en.
class AppLang {
  static const codes = ['hy', 'ru', 'en'];

  static final notifier = ValueNotifier<String>('hy');

  static void bind() {
    final stored = prefs.string('ui_lang');
    notifier.value = codes.contains(stored) ? stored : 'hy';
  }

  static String get code => notifier.value;

  static void setCode(String value) {
    final next = codes.contains(value) ? value : 'hy';
    prefs.setString('ui_lang', next);
    notifier.value = next;
  }

  /// Menu and server messages. Armenian UI sends `hy` (server also accepts `am`).
  static String get apiLocale => code;

  static String nativeName(String value) {
    switch (value) {
      case 'ru':
        return 'Русский';
      case 'en':
        return 'English';
      default:
        return 'Հայերեն';
    }
  }
}
