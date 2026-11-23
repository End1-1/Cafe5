import 'package:kitchen_service_ready/core/api_client.dart';
import 'package:kitchen_service_ready/core/prefs.dart';

/// Staff enters with PIN only (`f_altpassword`). No username/password screen.
class KitchenAuth {
  KitchenAuth(this.prefs, this.api);

  final AppPrefs prefs;
  final ApiClient api;

  static const routePinLogin = 'engine/v2/worker/user-login/pin-login';

  bool get isStaffLoggedIn => prefs.staffToken.isNotEmpty;

  Future<void> pinLogin(String pin) async {
    final cleaned = pin.trim();
    if (cleaned.isEmpty) {
      throw ApiException('PIN is empty');
    }
    if (prefs.serverHost.trim().isEmpty) {
      throw ApiException('Set server host in Settings');
    }

    final r = await api.post(
      routePinLogin,
      {'pin': cleaned, 'nootp': true},
      bearerOverride: '',
    );

    final token = _extractToken(r);
    if (token.isEmpty) {
      throw ApiException('Access denied');
    }
    prefs.staffToken = token;

    final userdata = r['userdata'] ?? r['user'];
    if (userdata is Map) {
      final uid = userdata['f_id'] ?? userdata['f_user'];
      prefs.staffUserId = int.tryParse('$uid') ?? 0;
      final last = '${userdata['f_last'] ?? ''}'.trim();
      final first = '${userdata['f_first'] ?? ''}'.trim();
      if (last.isNotEmpty) {
        final initial = first.isNotEmpty ? '${first[0]}.' : '';
        prefs.staffName = '$last $initial'.trim();
      } else {
        prefs.staffName = first;
      }
    }
  }

  String _extractToken(Map<String, dynamic> r) {
    final direct = '${r['token'] ?? r['sessionkey'] ?? ''}';
    if (direct.isNotEmpty) return direct;
    final data = r['data'];
    if (data is Map) {
      final t = '${data['sessionkey'] ?? data['token'] ?? ''}';
      if (t.isNotEmpty) return t;
    }
    return '';
  }

  void logoutStaff() {
    prefs.clearStaffSession();
  }
}
