import 'package:picassowaiter/utils/http_query.dart';

class WaiterCallException implements Exception {
  final String message;
  WaiterCallException(this.message);
  @override
  String toString() => message;
}

class WaiterCall {
  static Future<Map<String, dynamic>> post(
    String route,
    Map<String, dynamic> body,
  ) async {
    final r = await HttpQuery(route).request(body);
    if (r['status'] == 0) {
      final d = r['data'];
      throw WaiterCallException(d == null ? 'Request failed' : '$d');
    }
    final data = r['data'];
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return Map<String, dynamic>.from(r);
  }
}
