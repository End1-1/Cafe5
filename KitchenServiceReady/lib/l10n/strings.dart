import 'package:flutter/material.dart';

/// App languages: Armenian (`hy`), Russian (`ru`), English (`en`).
class AppLang {
  static const hy = 'hy';
  static const ru = 'ru';
  static const en = 'en';

  static const supported = [hy, ru, en];

  static String normalize(String? code) {
    final c = (code ?? '').trim().toLowerCase();
    if (c == 'ru') return ru;
    if (c == 'en') return en;
    if (c == 'am' || c == 'hy') return hy;
    return hy;
  }

  static Locale toLocale(String code) {
    switch (normalize(code)) {
      case ru:
        return const Locale('ru');
      case en:
        return const Locale('en');
      case hy:
      default:
        return const Locale('hy');
    }
  }

  static String displayName(String code) {
    switch (normalize(code)) {
      case ru:
        return 'Русский';
      case en:
        return 'English';
      case hy:
      default:
        return 'Հայերեն';
    }
  }
}

class LocaleController extends ChangeNotifier {
  LocaleController(this._code);

  String _code;

  String get code => _code;

  Locale get locale => AppLang.toLocale(_code);

  void setCode(String code) {
    final next = AppLang.normalize(code);
    if (next == _code) return;
    _code = next;
    notifyListeners();
  }
}

class S {
  static LocaleController? _locale;

  static void bind(LocaleController locale) {
    _locale = locale;
  }

  static String get code => _locale?.code ?? AppLang.hy;

  static String t(String key) {
    final lang = code;
    return _tables[lang]?[key] ?? _en[key] ?? _ru[key] ?? key;
  }

  static const Map<String, Map<String, String>> _tables = {
    AppLang.ru: _ru,
    AppLang.en: _en,
    AppLang.hy: _hy,
  };

  static const Map<String, String> _ru = {
    'app_title': 'КУХНЯ',
    'pin_title': 'PIN сотрудника',
    'connection': 'Подключение',
    'settings': 'Настройки',
    'server_host': 'Сервер (хост)',
    'use_https': 'HTTPS',
    'save': 'Сохранить',
    'logout': 'Выход',
    'poll_seconds': 'Обновление, сек',
    'allowed_statuses': 'Доступные статусы',
    'status_1': 'Принят',
    'status_2': 'Готовится',
    'status_3': 'Готово',
    'status_4': 'Отдан клиенту',
    'empty': 'Нет заказов на кухне',
    'pick_status': 'Статус',
    'confirm_served': 'Отметить как отданное клиенту? Строка исчезнет из списка.',
    'confirm_served_all': 'Отметить все позиции заказа как отданные? Они исчезнут из списка.',
    'cancel': 'Отмена',
    'ok': 'OK',
    'stay_logged_in': 'Оставаться в системе',
    'loading': 'Загрузка…',
    'error': 'Ошибка',
    'qty': 'Кол-во',
    'table': 'Стол',
    'order': 'Заказ',
    'refresh': 'Обновить',
    'no_statuses': 'В настройках не выбран ни один статус',
    'language': 'Язык',
  };

  static const Map<String, String> _en = {
    'app_title': 'KITCHEN',
    'pin_title': 'Staff PIN',
    'connection': 'Connection',
    'settings': 'Settings',
    'server_host': 'Server host',
    'use_https': 'HTTPS',
    'save': 'Save',
    'logout': 'Log out',
    'poll_seconds': 'Refresh, sec',
    'allowed_statuses': 'Allowed statuses',
    'status_1': 'Accepted',
    'status_2': 'Cooking',
    'status_3': 'Ready',
    'status_4': 'Served',
    'empty': 'No kitchen orders',
    'pick_status': 'Status',
    'confirm_served': 'Mark as served to the guest? The line will disappear from the list.',
    'confirm_served_all': 'Mark all order lines as served? They will disappear from the list.',
    'cancel': 'Cancel',
    'ok': 'OK',
    'stay_logged_in': 'Stay signed in',
    'loading': 'Loading…',
    'error': 'Error',
    'qty': 'Qty',
    'table': 'Table',
    'order': 'Order',
    'refresh': 'Refresh',
    'no_statuses': 'No statuses selected in settings',
    'language': 'Language',
  };

  static const Map<String, String> _hy = {
    'app_title': 'ԽՈՀԱՆՈՑ',
    'pin_title': 'Աշխատակցի PIN',
    'connection': 'Միացում',
    'settings': 'Կարգավորումներ',
    'server_host': 'Սերվեր (հոսթ)',
    'use_https': 'HTTPS',
    'save': 'Պահել',
    'logout': 'Ելք',
    'poll_seconds': 'Թարմացում, վրկ',
    'allowed_statuses': 'Թույլատրված կարգավիճակներ',
    'status_1': 'Ընդունված',
    'status_2': 'Պատրաստվում է',
    'status_3': 'Պատրաստ է',
    'status_4': 'Հանձնված է',
    'empty': 'Խոհանոցում պատվերներ չկան',
    'pick_status': 'Կարգավիճակ',
    'confirm_served': 'Նշե՞լ որպես հաճախորդին հանձնված։ Տողը կանհետանա ցուցակից։',
    'confirm_served_all': 'Նշե՞լ պատվերի բոլոր տողերը որպես հանձնված։ Դրանք կանհետանան ցուցակից։',
    'cancel': 'Չեղարկել',
    'ok': 'OK',
    'stay_logged_in': 'Մնալ համակարգում',
    'loading': 'Բեռնում…',
    'error': 'Սխալ',
    'qty': 'Քանակ',
    'table': 'Սեղան',
    'order': 'Պատվեր',
    'refresh': 'Թարմացնել',
    'no_statuses': 'Կարգավորումներում կարգավիճակ ընտրված չէ',
    'language': 'Լեզու',
  };
}
