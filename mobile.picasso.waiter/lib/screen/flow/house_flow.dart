import 'package:flutter/material.dart';
import 'package:picassowaiter/model/model.dart';
import 'package:picassowaiter/screen/flow/service_flow.dart';
import 'package:picassowaiter/theme/app_lang.dart';
import 'package:picassowaiter/theme/ui_text.dart';
import 'package:picassowaiter/theme/waiter_colors.dart';
import 'package:picassowaiter/ui/waiter_chrome.dart';
import 'package:picassowaiter/utils/prefs.dart';
import 'package:picassowaiter/utils/waiter_call.dart';

Future<void> showWaiterSheet(BuildContext context, WMModel model, {VoidCallback? onSync}) {
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      void open(Widget screen) {
        Navigator.pop(ctx);
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text(UiText.t('Requests')),
              onTap: () => open(RequestsScreen(model: model)),
            ),
            ListTile(
              leading: const Icon(Icons.soup_kitchen_outlined),
              title: Text(UiText.t('Kitchen')),
              onTap: () => open(const KitchenScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text(UiText.t('Transfer')),
              onTap: () => open(const TransferScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(UiText.t('Notifications')),
              onTap: () => open(NotificationsScreen(model: model)),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(UiText.t('Profile')),
              onTap: () => open(ProfileScreen(model: model, onSync: onSync)),
            ),
            ListTile(
              leading: const Icon(Icons.settings_ethernet),
              title: Text(UiText.t('Connection')),
              onTap: () {
                Navigator.pop(ctx);
                model.navigation.openConnectionSettings(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(UiText.t('Sign out')),
              onTap: () {
                Navigator.pop(ctx);
                model.navigation.logout();
              },
            ),
          ],
        ),
      );
    },
  );
}

class RequestsScreen extends StatefulWidget {
  final WMModel model;
  const RequestsScreen({super.key, required this.model});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  List<Map<String, dynamic>> rows = [];
  String filter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await WaiterCall.post('engine/v2/waiter/hall/signals', {});
      final list = r['signals'];
      if (list is List && mounted) {
        setState(() {
          rows = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    } catch (_) {}
  }

  String _title(String kind) {
    switch (kind) {
      case 'bill':
        return UiText.t('Request bill');
      case 'assistance':
        return UiText.t('Assistance');
      default:
        return UiText.t('Call waiter');
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = rows.where((e) {
      if (filter == 'bill') return e['f_kind'] == 'bill';
      if (filter == 'kitchen') return false;
      return true;
    }).toList();
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: UiText.t('Requests'), onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final row in shown)
                  WaiterCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(_title('${row['f_kind']}')),
                      subtitle: Text('${row['f_table_name']} · ${row['f_created'] ?? ''}'),
                      trailing: TextButton(
                        onPressed: () async {
                          await WaiterCall.post('engine/v2/waiter/hall/close-signal', {
                            'table': row['f_table_id'],
                            'kind': row['f_kind'],
                          });
                          _load();
                        },
                        child: Text(UiText.t('Mark done')),
                      ),
                      onTap: () {
                        final id = int.tryParse('${row['f_table_id']}') ?? 0;
                        if (id > 0) widget.model.navigation.openWaiterTable(id);
                      },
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

class KitchenScreen extends StatefulWidget {
  const KitchenScreen({super.key});

  @override
  State<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends State<KitchenScreen> {
  List<Map<String, dynamic>> orders = [];
  bool byDish = false;

  @override
  void initState() {
    super.initState();
    WaiterCall.post('engine/v2/waiter/in-progress/get', {}).then((r) {
      final list = r['data'];
      if (list is List && mounted) {
        setState(() {
          orders = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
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
          WaiterHeader(title: UiText.t('Kitchen'), onBack: () => Navigator.pop(context)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text(UiText.t('By table')),
                    selected: !byDish,
                    onSelected: (_) => setState(() => byDish = false),
                  ),
                ),
                Expanded(
                  child: ChoiceChip(
                    label: Text(UiText.t('By dish')),
                    selected: byDish,
                    onSelected: (_) => setState(() => byDish = true),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                if (!byDish)
                  for (final o in orders)
                    WaiterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${o['f_table_name']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          for (final line in (o['lines'] as List? ?? []))
                            if (line is Map)
                              Text('${line['f_goods_name']} · ${kitchenLabel(int.tryParse('${line['f_status']}') ?? 0)}'),
                        ],
                      ),
                    )
                else
                  for (final o in orders)
                    for (final line in (o['lines'] as List? ?? []))
                      if (line is Map)
                        WaiterCard(
                          child: Text('${line['f_goods_name']} · ${o['f_table_name']}'),
                        ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  final WMModel model;
  const NotificationsScreen({super.key, required this.model});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final next = <Map<String, dynamic>>[];
    try {
      final signals = await WaiterCall.post('engine/v2/waiter/hall/signals', {});
      final list = signals['signals'];
      if (list is List) {
        for (final row in list.whereType<Map>()) {
          next.add({
            'title': row['f_kind'] == 'bill' ? UiText.t('Request bill') : UiText.t('Call waiter'),
            'sub': '${row['f_table_name']} · ${row['f_created'] ?? ''}',
            'table': row['f_table_id'],
          });
        }
      }
    } catch (_) {}
    try {
      final kitchen = await WaiterCall.post('engine/v2/waiter/in-progress/get', {});
      final list = kitchen['data'];
      if (list is List) {
        for (final o in list.whereType<Map>()) {
          final lines = o['lines'];
          var ready = 0;
          if (lines is List) {
            for (final line in lines.whereType<Map>()) {
              if ('${line['f_status']}' == '3') ready++;
            }
          }
          if (ready > 0) {
            next.add({
              'title': UiText.t('Kitchen ready'),
              'sub': '${o['f_table_name']} · $ready',
              'table': o['f_table'],
            });
          }
        }
      }
    } catch (_) {}
    if (mounted) setState(() => items = next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: UiText.t('Notifications'), onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final item in items)
                  WaiterCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${item['title']}'),
                      subtitle: Text('${item['sub']}'),
                      onTap: () {
                        final id = int.tryParse('${item['table']}') ?? 0;
                        if (id > 0) widget.model.navigation.openWaiterTable(id);
                      },
                    ),
                  ),
                Text(UiText.t('Tap alert'), textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final WMModel model;
  final VoidCallback? onSync;
  const ProfileScreen({super.key, required this.model, this.onSync});

  @override
  Widget build(BuildContext context) {
    final name = prefs.string('staff_full_name').isEmpty
        ? prefs.string('staff_name')
        : prefs.string('staff_full_name');
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(title: UiText.t('Profile'), onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                WaiterCard(child: Text(name.isEmpty ? '—' : name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(UiText.t('On duty')),
                        selected: true,
                        onSelected: (_) {},
                      ),
                    ),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(UiText.t('Off duty')),
                        selected: false,
                        onSelected: (_) => model.navigation.logout(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(UiText.t('Language'), style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ValueListenableBuilder<String>(
                  valueListenable: AppLang.notifier,
                  builder: (context, code, _) {
                    return Column(
                      children: [
                        for (final c in AppLang.codes)
                          RadioListTile<String>(
                            value: c,
                            groupValue: code,
                            title: Text(AppLang.nativeName(c)),
                            onChanged: (v) {
                              if (v == null) return;
                              AppLang.setCode(v);
                              onSync?.call();
                            },
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => model.navigation.logout(),
                  child: Text(UiText.t('Sign out'), style: const TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OpenGuestsScreen extends StatefulWidget {
  final String tableName;
  final String hallName;
  const OpenGuestsScreen({super.key, required this.tableName, this.hallName = ''});

  @override
  State<OpenGuestsScreen> createState() => _OpenGuestsScreenState();
}

class _OpenGuestsScreenState extends State<OpenGuestsScreen> {
  int guests = 2;
  final note = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaiterColors.surface,
      body: Column(
        children: [
          WaiterHeader(
            title: '${widget.tableName} / ${UiText.t('Open table')}',
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                WaiterCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.tableName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      if (widget.hallName.isNotEmpty)
                        Text(widget.hallName, style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
                Text(UiText.t('Guest count'), style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: guests > 1 ? () => setState(() => guests--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$guests', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                    IconButton(onPressed: () => setState(() => guests++), icon: const Icon(Icons.add)),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (var n = 1; n <= 6; n++)
                      ChoiceChip(
                        label: Text(n == 6 ? '6+' : '$n'),
                        selected: n == 6 ? guests >= 6 : guests == n,
                        onSelected: (_) => setState(() => guests = n),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(UiText.t('Note optional'), style: const TextStyle(fontWeight: FontWeight.w800)),
                TextField(
                  controller: note,
                  decoration: InputDecoration(hintText: UiText.t('Seat note hint')),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: WaiterPrimaryButton(
              label: UiText.t('Open table'),
              onPressed: () => Navigator.pop(context, {
                'guests': guests,
                'note': note.text.trim(),
              }),
            ),
          ),
        ],
      ),
    );
  }
}

