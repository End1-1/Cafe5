import 'package:kitchen_service_ready/core/api_client.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_models.dart';

class KitchenRepository {
  KitchenRepository(this.api);

  final ApiClient api;

  static const routeGet = 'engine/v2/waiter/in-progress/get';
  static const routeUpdate = 'engine/v2/waiter/in-progress/update-status';

  Future<List<KitchenOrder>> fetchLive() async {
    final r = await api.post(routeGet, {});
    return _parseOrders(r['data']);
  }

  Future<List<KitchenOrder>> updateStatus(String lineId, int status) async {
    final r = await api.post(routeUpdate, {
      'id': lineId,
      'status': status,
    });
    return _parseOrders(r['data']);
  }

  Future<List<KitchenOrder>> updateStatuses(
    List<String> lineIds,
    int status,
  ) async {
    List<KitchenOrder> last = [];
    for (var i = 0; i < lineIds.length; i++) {
      last = await updateStatus(lineIds[i], status);
    }
    return last;
  }

  List<KitchenOrder> _parseOrders(dynamic data) {
    if (data is! List) return [];
    final orders = <KitchenOrder>[];
    for (final item in data) {
      KitchenOrder? order;
      if (item is Map<String, dynamic>) {
        order = KitchenOrder.fromJson(item);
      } else if (item is Map) {
        order = KitchenOrder.fromJson(Map<String, dynamic>.from(item));
      }
      if (order != null && order.lines.isNotEmpty) {
        orders.add(order);
      }
    }
    orders.sort((a, b) {
      final at = a.openedAt;
      final bt = b.openedAt;
      if (at == null && bt == null) return 0;
      if (at == null) return 1;
      if (bt == null) return -1;
      return at.compareTo(bt);
    });
    return orders;
  }
}
