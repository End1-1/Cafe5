import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs._(this._p);

  final SharedPreferences _p;

  static const defaultServerHost = 'development.picassocloud.com';

  static Future<AppPrefs> open() async {
    final p = await SharedPreferences.getInstance();
    return AppPrefs._(p);
  }

  String get serverHost {
    final v = (_p.getString('server_host') ?? '').trim();
    return v.isEmpty ? defaultServerHost : v;
  }

  set serverHost(String v) => _p.setString('server_host', v.trim());

  bool get useHttps => _p.getBool('use_https') ?? true;

  set useHttps(bool v) => _p.setBool('use_https', v);

  String get staffToken => _p.getString('staff_token') ?? '';

  set staffToken(String v) => _p.setString('staff_token', v);

  String get activeToken => staffToken;

  /// `version.build` for X-Application-Version (server compares first 3 parts).
  String get appVersion => _p.getString('app_version') ?? '1.0.0';

  set appVersion(String v) => _p.setString('app_version', v);

  String get staffName => _p.getString('staff_name') ?? '';

  set staffName(String v) => _p.setString('staff_name', v);

  int get staffUserId => _p.getInt('staff_user_id') ?? 0;

  set staffUserId(int v) => _p.setInt('staff_user_id', v);

  bool get stayLoggedIn => _p.getBool('stay_logged_in') ?? false;

  set stayLoggedIn(bool v) => _p.setBool('stay_logged_in', v);

  int get pollSeconds {
    final v = _p.getInt('poll_seconds') ?? 30;
    return v < 5 ? 5 : v;
  }

  set pollSeconds(int v) => _p.setInt('poll_seconds', v < 5 ? 5 : v);

  bool statusEnabled(int status) => _p.getBool('status_enabled_$status') ?? true;

  void setStatusEnabled(int status, bool enabled) {
    _p.setBool('status_enabled_$status', enabled);
  }

  List<int> get enabledStatuses {
    return [1, 2, 3, 4].where(statusEnabled).toList();
  }

  bool get isConnectionConfigured => serverHost.isNotEmpty;

  /// UI + API language: `hy` | `ru` | `en`. Default Armenian.
  String get languageCode {
    final v = (_p.getString('language_code') ?? '').trim().toLowerCase();
    if (v == 'hy' || v == 'am') return 'hy';
    if (v == 'en') return 'en';
    if (v == 'ru') return 'ru';
    return 'hy';
  }

  set languageCode(String v) {
    final c = v.trim().toLowerCase();
    if (c == 'en') {
      _p.setString('language_code', 'en');
    } else if (c == 'ru') {
      _p.setString('language_code', 'ru');
    } else {
      _p.setString('language_code', 'hy');
    }
  }

  /// Backend Translator accepts hy/ru; for en send en (server may fall back).
  String get apiLocale => languageCode == 'hy' ? 'hy' : languageCode;

  void clearStaffSession() {
    _p.remove('staff_token');
    _p.remove('staff_name');
    _p.setInt('staff_user_id', 0);
  }
}
