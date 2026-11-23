class KitchenLine {
  KitchenLine({
    required this.id,
    required this.qty,
    required this.name,
    required this.status,
    this.comment = '',
    this.readyAt = '',
    this.startedAt = '',
  });

  final String id;
  final double qty;
  final String name;
  final int status;
  final String comment;
  final String readyAt;
  final String startedAt;

  factory KitchenLine.fromJson(Map<String, dynamic> j) {
    return KitchenLine(
      id: '${j['f_goods_row_id'] ?? ''}',
      qty: double.tryParse('${j['f_qty'] ?? 0}') ?? 0,
      name: '${j['f_goods_name'] ?? ''}',
      status: int.tryParse('${j['f_status'] ?? 1}') ?? 1,
      comment: '${j['f_comment'] ?? ''}',
      readyAt: '${j['f_ready_at'] ?? ''}',
      startedAt: '${j['f_line_started_at'] ?? ''}',
    );
  }
}

class KitchenOrder {
  KitchenOrder({
    required this.headerId,
    required this.prefix,
    required this.tableId,
    required this.hallId,
    required this.tableName,
    required this.hallName,
    required this.dateOpen,
    required this.timeOpen,
    required this.lines,
  });

  final String headerId;
  final String prefix;
  final int tableId;
  final int hallId;
  final String tableName;
  final String hallName;
  final String dateOpen;
  final String timeOpen;
  final List<KitchenLine> lines;

  String get openedLabel {
    final d = dateOpen.trim();
    final t = timeOpen.trim();
    if (d.isEmpty && t.isEmpty) return '';
    if (t.isEmpty) return d;
    if (d.isEmpty) return t;
    return '$d $t';
  }

  DateTime? get openedAt {
    final label = openedLabel;
    if (label.isEmpty) return null;
    return DateTime.tryParse(label.replaceFirst(' ', 'T')) ??
        DateTime.tryParse(label);
  }

  factory KitchenOrder.fromJson(Map<String, dynamic> j) {
    final rawLines = j['lines'];
    final lines = <KitchenLine>[];
    if (rawLines is List) {
      for (final item in rawLines) {
        if (item is Map<String, dynamic>) {
          lines.add(KitchenLine.fromJson(item));
        } else if (item is Map) {
          lines.add(KitchenLine.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return KitchenOrder(
      headerId: '${j['f_header_id'] ?? ''}',
      prefix: '${j['f_order_prefix'] ?? ''}',
      tableId: int.tryParse('${j['f_table'] ?? 0}') ?? 0,
      hallId: int.tryParse('${j['f_hall'] ?? 0}') ?? 0,
      tableName: '${j['f_table_name'] ?? ''}',
      hallName: '${j['f_hall_name'] ?? ''}',
      dateOpen: '${j['f_date_open'] ?? ''}',
      timeOpen: '${j['f_time_open'] ?? ''}',
      lines: lines,
    );
  }
}
