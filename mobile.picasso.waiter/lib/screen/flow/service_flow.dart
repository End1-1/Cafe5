import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:picassowaiter/bloc/app_bloc.dart';
import 'package:picassowaiter/screen/order.dart';
import 'package:picassowaiter/theme/ui_text.dart';
import 'package:picassowaiter/theme/waiter_colors.dart';
import 'package:picassowaiter/ui/waiter_chrome.dart';
import 'package:picassowaiter/utils/prefs.dart';
import 'package:picassowaiter/utils/waiter_call.dart';
import 'package:picassowaiter/utils/waiter_order_v2.dart';

String kitchenLabel(int status) {
  switch (status) {
    case 1:
      return UiText.t('Accepted');
    case 2:
      return UiText.t('Preparing');
    case 3:
      return UiText.t('Ready');
    case 4:
      return UiText.t('Served');
    default:
      return UiText.t('In kitchen');
  }
}

Color kitchenColor(int status) {
  switch (status) {
    case 3:
      return WaiterColors.mint;
    case 2:
      return WaiterColors.bill;
    case 4:
      return const Color(0xFFE6EBE8);
    default:
      return const Color(0xFFD9E8FF);
  }
}

class OrderHome extends StatelessWidget {
  final WMOrder order;
  const OrderHome({super.key, required this.order});

  List<Map<String, dynamic>> _lines(OrderModel m) {
    return m.dishes
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((e) => '${e['f_parent'] ?? ''}'.isEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
        final om = order.orderModel;
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (p, c) => c is AppStateDishes || c is AppOpenOrderState,
      builder: (context, state) {
        final lines = _lines(om);
        final total = lines.fold<double>(0, (s, e) {
          final t = e['f_total'];
          if (t is num) return s + t.toDouble();
          final p = e['f_price'];
          final q = e['f_qty1'];
          if (p is num && q is num) return s + p.toDouble() * q.toDouble();
          return s;
        });
        return Column(
          children: [
            if (om.guestCount > 1)
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    for (var g = 1; g <= om.guestCount; g++)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('${UiText.t('Guest')} $g'),
                          selected: om.currentGuest == g,
                          onSelected: (_) {
                            om.currentGuest = g;
                            om.bumpMenu();
                          },
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: lines.isEmpty
                  ? Center(child: Text(UiText.t('No dishes')))
                  : ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        for (final line in lines)
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditLineScreen(host: order, line: line),
                              ),
                            ),
                            child: WaiterCard(
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: WaiterColors.mint,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(Icons.restaurant, color: WaiterColors.primary),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${line['f_name']}',
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          '${UiText.t('Guest')} ${line['f_guest_no'] == 0 ? om.currentGuest : line['f_guest_no']}',
                                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: kitchenColor(int.tryParse('${line['f_process_status']}') ?? 0),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      kitchenLabel(int.tryParse('${line['f_process_status']}') ?? 0),
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        WaiterCard(
                          child: Row(
                            children: [
                              Text('${lines.length} ${UiText.t('Items')}'),
                              const Spacer(),
                              Text(
                                prefs.number(total),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: WaiterColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SplitBillScreen(host: order)),
                  ),
                  child: Text(UiText.t('Equal split')),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TransferScreen(
                        sourceName: om.tableName,
                        orderId: '${om.order['f_id'] ?? ''}',
                      ),
                    ),
                  ),
                  child: Text(UiText.t('Transfer')),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Row(
                children: [
                  _act(UiText.t('Add'), Icons.add, WaiterColors.mintDeep, Colors.white, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DishMenuScreen(host: order)),
                    );
                  }),
                  _act(UiText.t('Edit'), Icons.edit_outlined, WaiterColors.mint, WaiterColors.ink, () {
                    if (lines.isEmpty) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditLineScreen(host: order, line: lines.first),
                      ),
                    );
                  }),
                  _act(UiText.t('Print'), Icons.print_outlined, WaiterColors.mint, WaiterColors.ink,
                      order.printServiceStay),
                  _act(UiText.t('Bill'), Icons.receipt_long_outlined, WaiterColors.mint, WaiterColors.ink, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PaymentScreen(host: order)),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _act(String label, IconData icon, Color bg, Color fg, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 20),
                  Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DishMenuScreen extends StatefulWidget {
  final WMOrder host;
  const DishMenuScreen({super.key, required this.host});

  @override
  State<DishMenuScreen> createState() => _DishMenuScreenState();
}

class _DishMenuScreenState extends State<DishMenuScreen> {
  String _part = '';

  @override
  void initState() {
    super.initState();
    final parts = widget.host.orderModel.menu.part1();
    if (parts.isNotEmpty) _part = '${parts.first}';
  }

  @override
  Widget build(BuildContext context) {
    final om = widget.host.orderModel;
    final parts = om.menu.part1();
    final dishes = om.menu.dishes(om.currentMenuName, '', part1filter: _part);
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(
            title: UiText.t('Menu'),
            onBack: () => Navigator.pop(context),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              children: [
                for (final p in parts)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text('$p'),
                      selected: _part == '$p',
                      selectedColor: WaiterColors.mintDeep,
                      labelStyle: TextStyle(
                        color: _part == '$p' ? Colors.white : WaiterColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _part = '$p'),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final raw in dishes)
                  if (raw is Map)
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DishCardScreen(
                            host: widget.host,
                            dish: Map<String, dynamic>.from(raw),
                          ),
                        ),
                      ),
                      child: WaiterCard(
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: WaiterColors.mint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${raw['f_name']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text(
                                    '${raw['f_part2name'] ?? ''}',
                                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              prefs.number((raw['f_price'] as num?) ?? 0),
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(width: 8),
                            CircleAvatar(
                              backgroundColor: WaiterColors.mintDeep,
                              child: const Icon(Icons.add, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DishCardScreen extends StatefulWidget {
  final WMOrder host;
  final Map<String, dynamic> dish;
  const DishCardScreen({super.key, required this.host, required this.dish});

  @override
  State<DishCardScreen> createState() => _DishCardScreenState();
}

class _Mod {
  final int id;
  final String name;
  final double price;
  final bool required;
  _Mod(this.id, this.name, this.price, this.required);
}

class _Variant {
  final int goodsId;
  final double price;
  final String type;
  final String size;
  final String measurement;
  _Variant(this.goodsId, this.price, this.type, this.size, this.measurement);
}

class _DishCardScreenState extends State<DishCardScreen> {
  int qty = 1;
  List<_Mod> mods = [];
  final selected = <int>{};
  List<_Variant> variants = [];
  String? type;
  String? size;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    final fd = WaiterOrderV2.parseJsonMap(widget.dish['f_data']);
    final rawMods = fd['f_modificators'];
    if (rawMods is List) {
      for (final m in rawMods) {
        if (m is! Map) continue;
        final id = int.tryParse('${m['f_id'] ?? 0}') ?? 0;
        if (id <= 0) continue;
        final req = m['f_required'] == true || m['f_required'] == 1 || m['f_required'] == '1';
        mods.add(_Mod(id, '${m['f_name'] ?? ''}', (m['f_price'] as num?)?.toDouble() ?? 0, req));
        if (req) selected.add(id);
      }
    }
    _loadVariants();
  }

  Future<void> _loadVariants() async {
    final typeId = int.tryParse('${widget.dish['f_type']}') ?? 0;
    if (typeId != WaiterOrderV2.goodsTypePackage) {
      setState(() => loading = false);
      return;
    }
    try {
      final r = await WaiterCall.post('engine/v2/waiter/menu/complectation', {
        'dish': widget.dish['f_dish'],
      });
      final rows = r['rows'];
      if (rows is List) {
        for (final row in rows) {
          if (row is! Map) continue;
          variants.add(_Variant(
            int.tryParse('${row['goods_id']}') ?? 0,
            (row['price'] as num?)?.toDouble() ?? 0,
            '${row['attr_type'] ?? ''}',
            '${row['attr_size'] ?? ''}',
            '${row['attr_measurement'] ?? ''}',
          ));
        }
      }
      if (variants.isNotEmpty) {
        type = variants.first.type;
        size = variants.first.size;
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  List<String> get types => variants.map((e) => e.type).where((e) => e.isNotEmpty).toSet().toList();
  List<String> get sizes => variants.map((e) => e.size).where((e) => e.isNotEmpty).toSet().toList();

  _Variant? get chosen {
    if (variants.isEmpty) return null;
    for (final v in variants) {
      if ((type == null || type!.isEmpty || v.type == type) &&
          (size == null || size!.isEmpty || v.size == size)) {
        return v;
      }
    }
    return variants.first;
  }

  double get price {
    final base = chosen?.price ?? ((widget.dish['f_price'] as num?)?.toDouble() ?? 0);
    var extra = 0.0;
    for (final m in mods) {
      if (selected.contains(m.id)) extra += m.price;
    }
    return (base + extra) * qty;
  }

  void _add() {
    final picked = mods
        .where((m) => selected.contains(m.id))
        .map((m) => {'f_id': m.id, 'f_name': m.name, 'f_price': m.price})
        .toList();
    final v = chosen;
    final missing = mods.where((m) => m.required && !selected.contains(m.id)).toList();
    if (missing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${UiText.t('Required')}: ${missing.first.name}')),
      );
      return;
    }
    widget.dish['f_qty'] = qty;
    widget.host.addConfiguredDish(
      widget.dish,
      guest: widget.host.orderModel.guestCount > 0 ? widget.host.orderModel.currentGuest : null,
      modifiers: picked,
      price: chosen == null
          ? ((widget.dish['f_price'] as num?)?.toDouble() ?? 0) +
              mods.where((m) => selected.contains(m.id)).fold<double>(0, (s, m) => s + m.price)
          : (v?.price ?? 0) +
              mods.where((m) => selected.contains(m.id)).fold<double>(0, (s, m) => s + m.price),
      dishId: v?.goodsId,
      type: v == null ? null : WaiterOrderV2.goodsTypeGoods,
      extraData: v == null
          ? null
          : {
              'f_package_id': widget.dish['f_dish'],
              'f_package_name': widget.dish['f_name'],
              'f_dynamic_attributes': {
                if ((v.type).isNotEmpty) 'Type': v.type,
                if ((v.size).isNotEmpty) 'Size': v.size,
                if (v.measurement.isNotEmpty) 'Measurement': v.measurement,
              },
            },
      bakeModifiers: v == null && picked.isNotEmpty,
    );
    Navigator.pop(context);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: '${widget.dish['f_name']}', onBack: () => Navigator.pop(context)),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text('${widget.dish['f_name']}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      if (types.length > 1) ...[
                        Text(UiText.t('Type'), style: const TextStyle(fontWeight: FontWeight.w700)),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final t in types)
                              ChoiceChip(
                                label: Text(t),
                                selected: type == t,
                                onSelected: (_) => setState(() => type = t),
                              ),
                          ],
                        ),
                      ],
                      if (sizes.length > 1) ...[
                        const SizedBox(height: 8),
                        Text(UiText.t('Size'), style: const TextStyle(fontWeight: FontWeight.w700)),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final s in sizes)
                              ChoiceChip(
                                label: Text(s),
                                selected: size == s,
                                selectedColor: WaiterColors.mintDeep,
                                labelStyle: TextStyle(color: size == s ? Colors.white : WaiterColors.ink),
                                onSelected: (_) => setState(() => size = s),
                              ),
                          ],
                        ),
                      ],
                      if (mods.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(UiText.t('Extras'), style: const TextStyle(fontWeight: FontWeight.w700)),
                        for (final m in mods)
                          CheckboxListTile(
                            value: selected.contains(m.id),
                            title: Text(m.required ? '${m.name} · ${UiText.t('Required')}' : m.name),
                            secondary: Text(m.price == 0 ? '' : '+${prefs.number(m.price)}'),
                            onChanged: m.required
                                ? null
                                : (v) => setState(() {
                                      if (v == true) {
                                        selected.add(m.id);
                                      } else {
                                        selected.remove(m.id);
                                      }
                                    }),
                          ),
                      ],
                      Row(
                        children: [
                          IconButton(
                            onPressed: qty > 1 ? () => setState(() => qty--) : null,
                            icon: const Icon(Icons.remove),
                          ),
                          Text('$qty', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                          IconButton(onPressed: () => setState(() => qty++), icon: const Icon(Icons.add)),
                          const Spacer(),
                          Text(prefs.number(price), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: WaiterPrimaryButton(label: UiText.t('Add to order'), onPressed: loading ? null : _add),
          ),
        ],
      ),
    );
  }
}

class EditLineScreen extends StatefulWidget {
  final WMOrder host;
  final Map<String, dynamic> line;
  const EditLineScreen({super.key, required this.host, required this.line});

  @override
  State<EditLineScreen> createState() => _EditLineScreenState();
}

class _EditLineScreenState extends State<EditLineScreen> {
  late int qty;
  late int guest;
  late final TextEditingController comment;
  List<_Mod> mods = [];
  final selected = <int>{};

  @override
  void initState() {
    super.initState();
    qty = ((widget.line['f_qty1'] as num?) ?? 1).round().clamp(1, 99);
    guest = int.tryParse('${widget.line['f_guest_no']}') ?? 0;
    if (guest <= 0) guest = widget.host.orderModel.currentGuest;
    comment = TextEditingController(text: '${widget.line['f_comment'] ?? ''}');
    final menu = widget.host.orderModel.menu.firstDishOfId(
      widget.host.orderModel.currentMenuName,
      widget.line['f_dish'],
    );
    final fd = WaiterOrderV2.parseJsonMap(menu?['f_data']);
    final raw = fd['f_modificators'];
    final current = widget.line['_f_data'];
    final have = <int>{};
    if (current is Map && current['f_modificators'] is List) {
      for (final m in current['f_modificators'] as List) {
        if (m is Map) {
          final id = int.tryParse('${m['f_id'] ?? 0}') ?? 0;
          if (id > 0) have.add(id);
        }
      }
    }
    if (raw is List) {
      for (final m in raw) {
        if (m is! Map) continue;
        final id = int.tryParse('${m['f_id'] ?? 0}') ?? 0;
        if (id <= 0) continue;
        final req = m['f_required'] == true || m['f_required'] == 1 || '${m['f_required']}' == '1';
        mods.add(_Mod(id, '${m['f_name'] ?? ''}', (m['f_price'] as num?)?.toDouble() ?? 0, req));
        if (req || have.contains(id)) selected.add(id);
      }
    }
  }

  Future<void> _save() async {
    final line = widget.line;
    if (!WaiterOrderV2.isPrintedDishRow(line)) {
      widget.host.setLineQty(line, qty);
    }
    try {
      await WaiterCall.post('engine/v2/waiter/order/set-dish-comment', {
        'id': line['f_id'],
        'comment': comment.text.trim(),
      });
      await WaiterCall.post('engine/v2/waiter/order/set-dish-guest', {
        'id': line['f_id'],
        'guest': guest,
      });
      if (mods.isNotEmpty && !WaiterOrderV2.isPrintedDishRow(line)) {
        final r = await WaiterCall.post('engine/v2/waiter/order/set-dish-modifiers', {
          'id': line['f_id'],
          'modifiers': mods
              .where((m) => selected.contains(m.id))
              .map((m) => {'f_id': m.id})
              .toList(),
          'bill_round_to': WaiterOrderV2.billRoundTo(),
        });
        widget.host.orderModel.applyOrderFromApi(r);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final guests = widget.host.orderModel.guestCount;
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: '${widget.line['f_name']}', onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(UiText.t('Quantity'), style: const TextStyle(fontWeight: FontWeight.w700)),
                Row(
                  children: [
                    IconButton(onPressed: qty > 1 ? () => setState(() => qty--) : null, icon: const Icon(Icons.remove)),
                    Text('$qty', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    IconButton(onPressed: () => setState(() => qty++), icon: const Icon(Icons.add)),
                  ],
                ),
                Text(UiText.t('Guest'), style: const TextStyle(fontWeight: FontWeight.w700)),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var g = 1; g <= guests; g++)
                      ChoiceChip(
                        label: Text('$g'),
                        selected: guest == g,
                        onSelected: (_) => setState(() => guest = g),
                      ),
                  ],
                ),
                if (mods.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(UiText.t('Size and extras'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  for (final m in mods)
                    CheckboxListTile(
                      value: selected.contains(m.id),
                      title: Text(m.name),
                      onChanged: m.required || WaiterOrderV2.isPrintedDishRow(widget.line)
                          ? null
                          : (v) => setState(() {
                                if (v == true) {
                                  selected.add(m.id);
                                } else {
                                  selected.remove(m.id);
                                }
                              }),
                    ),
                ],
                TextField(
                  controller: comment,
                  decoration: InputDecoration(
                    labelText: UiText.t('Comment'),
                    hintText: UiText.t('Comment hint'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      widget.host.removeDish('${widget.line['f_id']}');
                      Navigator.pop(context);
                    },
                    child: Text(UiText.t('Remove item')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: WaiterPrimaryButton(label: UiText.t('Save line'), onPressed: _save)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentScreen extends StatefulWidget {
  final WMOrder host;
  const PaymentScreen({super.key, required this.host});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool card = true;
  bool partial = false;
  bool busy = false;

  Map<String, dynamic> get data =>
      WaiterOrderV2.parseJsonMap(widget.host.orderModel.order['_f_data']);

  double _num(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0;
  }

  double get total => _num(widget.host.orderModel.order['f_amounttotal']);

  double get paid =>
      _num(data['f_amount_cash']) +
      _num(data['f_amount_card']) +
      _num(data['f_amount_bank']) +
      _num(data['f_amount_idram']) +
      _num(data['f_amount_telcell']) +
      _num(data['f_amount_prepaid']);

  double get remaining => (total - paid).clamp(0, double.infinity);

  Future<void> _pay({bool close = false}) async {
    final id = '${widget.host.orderModel.order['f_id'] ?? ''}';
    if (id.isEmpty || busy) return;
    setState(() => busy = true);
    final body = <String, dynamic>{
      'id': id,
      'cashbox_id': prefs.cashboxId(),
      'f_amount_cash': _num(data['f_amount_cash']),
      'f_amount_card': _num(data['f_amount_card']),
      'f_amount_bank': _num(data['f_amount_bank']),
      'f_amount_idram': _num(data['f_amount_idram']),
      'f_amount_telcell': _num(data['f_amount_telcell']),
      'f_amount_other': _num(data['f_amount_other']),
      'f_amount_complimentary': _num(data['f_amount_complimentary']),
      'f_amount_debt': _num(data['f_amount_debt']),
      'f_amount_prepaid': _num(data['f_amount_prepaid']),
      'bill_round_to': WaiterOrderV2.billRoundTo(),
    };
    final add = remaining;
    if (card) {
      body['f_amount_card'] = _num(body['f_amount_card']) + add;
    } else {
      body['f_amount_cash'] = _num(body['f_amount_cash']) + add;
    }
    try {
      final r = await WaiterCall.post('engine/v2/waiter/order/set-amounts', body);
      widget.host.orderModel.applyOrderFromApi(r);
      final left = close || !partial;
      if (left && add >= 0) {
        await WaiterCall.post('engine/v2/waiter/order/close-order', {
          'id': id,
          'cashbox_id': prefs.cashboxId(),
        });
        if (mounted) {
          Navigator.pop(context);
          Navigator.pop(context, widget.host.popUnlock());
        }
        return;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: UiText.t('Bill'), onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(UiText.t('Card')),
                        selected: card,
                        onSelected: (_) => setState(() => card = true),
                      ),
                    ),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(UiText.t('Cash')),
                        selected: !card,
                        onSelected: (_) => setState(() => card = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                WaiterCard(
                  child: Column(
                    children: [
                      _row(UiText.t('Amount due'), total),
                      _row(UiText.t('Already paid'), paid),
                      _row(UiText.t('Remaining'), remaining),
                    ],
                  ),
                ),
                SwitchListTile(
                  title: Text(UiText.t('Partial payment')),
                  subtitle: Text(UiText.t('Partial hint')),
                  value: partial,
                  onChanged: (v) => setState(() => partial = v),
                ),
                WaiterPrimaryButton(
                  label: UiText.t('Pay'),
                  onPressed: busy || remaining <= 0.001 ? null : () => _pay(close: !partial),
                ),
                const SizedBox(height: 8),
                WaiterPrimaryButton(
                  label: remaining <= 0.001 ? UiText.t('Close table') : UiText.t('Balance due'),
                  onPressed: busy || remaining > 0.001 ? null : () => _pay(close: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          Text(prefs.number(value), style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class SplitBillScreen extends StatelessWidget {
  final WMOrder host;
  const SplitBillScreen({super.key, required this.host});

  @override
  Widget build(BuildContext context) {
    final lines = host.orderModel.dishes.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((e) => '${e['f_parent'] ?? ''}'.isEmpty).toList();
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: UiText.t('Bill'), onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (var g = 1; g <= host.orderModel.guestCount; g++) ...[
                  Text('${UiText.t('Guest')} $g', style: const TextStyle(fontWeight: FontWeight.w800)),
                  for (final line in lines.where((e) => (int.tryParse('${e['f_guest_no']}') ?? 1) == g))
                    WaiterCard(
                      child: Row(
                        children: [
                          Expanded(child: Text('${line['f_name']}')),
                          Text(prefs.number((line['f_total'] as num?) ?? 0)),
                        ],
                      ),
                    ),
                ],
                OutlinedButton(
                  onPressed: () async {
                    final guests = host.orderModel.guestCount;
                    var i = 0;
                    for (final line in lines) {
                      i++;
                      final g = ((i - 1) % guests) + 1;
                      try {
                        await WaiterCall.post('engine/v2/waiter/order/set-dish-guest', {
                          'id': line['f_id'],
                          'guest': g,
                        });
                      } catch (_) {}
                    }
                    host.orderModel.refresh();
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(UiText.t('Equal split')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TransferScreen extends StatefulWidget {
  final String? sourceName;
  final String? orderId;
  const TransferScreen({
    super.key,
    this.sourceName,
    this.orderId,
  });

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  bool merge = false;
  int? target;
  List<Map<String, dynamic>> tables = [];

  @override
  void initState() {
    super.initState();
    WaiterCall.post('engine/v2/waiter/hall/get', {}).then((r) {
      final list = r['tables'];
      if (list is List && mounted) {
        setState(() {
          tables = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: UiText.t('Transfer'), onBack: () => Navigator.pop(context)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text(UiText.t('Transfer')),
                    selected: !merge,
                    onSelected: (_) => setState(() => merge = false),
                  ),
                ),
                Expanded(
                  child: ChoiceChip(
                    label: Text(UiText.t('Merge')),
                    selected: merge,
                    onSelected: (_) => setState(() => merge = true),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Text('${UiText.t('Source table')}: ${widget.sourceName ?? ''}'),
                const SizedBox(height: 8),
                Text(UiText.t('Target table')),
                for (final raw in tables)
                  ListTile(
                    title: Text('${raw['f_name']}'),
                    selected: target == raw['f_id'],
                    onTap: () => setState(() => target = int.tryParse('${raw['f_id']}')),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: WaiterPrimaryButton(
              label: UiText.t('Confirm transfer'),
              onPressed: target == null || widget.orderId == null
                  ? null
                  : () async {
                      try {
                        await WaiterCall.post('engine/v2/waiter/order/transfer-table', {
                          'id': widget.orderId,
                          'destination': target,
                          'locksrc': 'mobilewaiter-${prefs.getInt('userid')}',
                          'source_table_name': widget.sourceName ?? '',
                          'bill_round_to': WaiterOrderV2.billRoundTo(),
                        });
                        if (context.mounted) Navigator.pop(context, true);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                        }
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }
}
