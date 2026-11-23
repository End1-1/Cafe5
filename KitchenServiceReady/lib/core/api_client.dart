import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:kitchen_service_ready/core/app_navigator.dart';
import 'package:kitchen_service_ready/core/prefs.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient(this.prefs);

  final AppPrefs prefs;
  static const appName = 'picasso.kitchen.ready';

  Uri _uri(String route) {
    final path = route.startsWith('/') ? route.substring(1) : route;
    return prefs.useHttps
        ? Uri.https(prefs.serverHost, path)
        : Uri.http(prefs.serverHost, path);
  }

  bool _isAuthRoute(String route) {
    final r = route.toLowerCase();
    return r.contains('user-login/') || r.endsWith('login.php');
  }

  Future<Map<String, dynamic>> post(
    String route,
    Map<String, dynamic> body, {
    String? bearerOverride,
    int timeoutSec = 25,
  }) async {
    final locale = prefs.apiLocale;
    final payload = {
      ...body,
      'app': appName,
      'locale': locale,
      // Waiter/desktop sometimes send am for Armenian UI language code.
      'language': locale == 'hy' ? 'am' : locale,
      'nootp': true,
    };
    final bearer = bearerOverride ?? prefs.activeToken;
    final uri = _uri(route);
    if (kDebugMode) {
      debugPrint('POST $uri ${jsonEncode(payload)}');
    }

    late http.Response response;
    try {
      response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'X-Application-Name': appName,
              'X-Application-Version': prefs.appVersion,
              'Authorization': 'Bearer $bearer',
            },
            body: utf8.encode(jsonEncode(payload)),
          )
          .timeout(Duration(seconds: timeoutSec));
    } catch (e) {
      throw ApiException(e.toString());
    }

    final raw = utf8.decode(response.bodyBytes);
    if (kDebugMode) {
      debugPrint('RESP ${response.statusCode} $raw');
    }

    Map<String, dynamic> decoded = {};
    try {
      final j = jsonDecode(raw);
      if (j is Map<String, dynamic>) {
        decoded = j;
      } else if (j is Map) {
        decoded = Map<String, dynamic>.from(j);
      }
    } catch (_) {
      if (response.statusCode == 401) {
        _handleUnauthorized(route);
      }
      throw ApiException(
        raw.trim().isEmpty ? 'HTTP ${response.statusCode}' : raw.trim(),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      _handleUnauthorized(route);
      throw ApiException(_errorText(decoded, raw), statusCode: 401);
    }
    if (response.statusCode >= 300) {
      throw ApiException(_errorText(decoded, raw), statusCode: response.statusCode);
    }

    final status = decoded['status'];
    if (status == 0) {
      throw ApiException(_errorText(decoded, raw));
    }
    return decoded;
  }

  void _handleUnauthorized(String route) {
    // Wrong PIN stays on the PIN screen — do not wipe/navigate.
    if (_isAuthRoute(route)) return;
    prefs.clearStaffSession();
    prefs.stayLoggedIn = false;
    // Defer so we don't navigate during build/request stack.
    Future.microtask(() => AppNavigator.goToPin());
  }

  String _errorText(Map<String, dynamic> decoded, String raw) {
    final err = decoded['errorMessage'] ?? decoded['error'] ?? decoded['data'];
    if (err is String && err.trim().isNotEmpty) return err.trim();
    if (raw.trim().isNotEmpty) return raw.trim();
    return 'Request failed';
  }
}
