import 'package:flutter/material.dart';
import 'package:kitchen_service_ready/core/auth.dart';
import 'package:kitchen_service_ready/core/prefs.dart';
import 'package:kitchen_service_ready/core/theme.dart';
import 'package:kitchen_service_ready/features/auth/pin_screen.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_controller.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_models.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_repository.dart';
import 'package:kitchen_service_ready/features/kitchen/new_order_sound.dart';
import 'package:kitchen_service_ready/features/settings/settings_screen.dart';
import 'package:kitchen_service_ready/l10n/strings.dart';
import 'package:provider/provider.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) {
        final c = KitchenController(
          prefs: ctx.read<AppPrefs>(),
          repository: KitchenRepository(ctx.read()),
          sound: NewOrderSound(),
        );
        c.start();
        return c;
      },
      child: const _KitchenBody(),
    );
  }
}

class _KitchenBody extends StatelessWidget {
  const _KitchenBody();

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleController>();
    final ctrl = context.watch<KitchenController>();
    final prefs = context.watch<AppPrefs>();
    final title = prefs.staffName.isEmpty
        ? S.t('app_title')
        : '${S.t('app_title')} · ${prefs.staffName}';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: S.t('refresh'),
            onPressed: ctrl.loading ? null : () => ctrl.refresh(playSound: true),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: S.t('settings'),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              if (context.mounted) {
                context.read<KitchenController>().applyPollInterval();
              }
            },
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            tooltip: S.t('logout'),
            onPressed: () {
              context.read<KitchenAuth>().logoutStaff();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const PinScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (ctrl.loading) const LinearProgressIndicator(minHeight: 2),
          if (ctrl.error != null)
            Container(
              width: double.infinity,
              color: const Color(0xFFFFE8E8),
              padding: const EdgeInsets.all(10),
              child: Text(
                ctrl.error!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ctrl.refresh(playSound: true),
              child: ctrl.orders.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: Text(
                            S.t('empty'),
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: ctrl.orders.length,
                      itemBuilder: (context, index) {
                        final order = ctrl.orders[index];
                        return _OrderBlock(
                          order: order,
                          onHeaderTap: () => _pickStatus(
                            context,
                            lineIds: order.lines.map((e) => e.id).toList(),
                            multi: true,
                          ),
                          onLineTap: (line) => _pickStatus(
                            context,
                            lineIds: [line.id],
                            multi: false,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickStatus(
    BuildContext context, {
    required List<String> lineIds,
    required bool multi,
  }) async {
    final prefs = context.read<AppPrefs>();
    final enabled = prefs.enabledStatuses;
    if (enabled.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('no_statuses'))),
      );
      return;
    }

    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(S.t('pick_status')),
          contentPadding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final st in enabled)
                ListTile(
                  title: Text(S.t('status_$st')),
                  leading: Container(
                    width: 10,
                    height: 40,
                    color: AppTheme.statusColor(st),
                  ),
                  onTap: () => Navigator.pop(ctx, st),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.t('cancel')),
            ),
          ],
        );
      },
    );

    if (chosen == null || !context.mounted) return;

    if (chosen == 4) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(S.t('status_4')),
          content: Text(S.t(multi ? 'confirm_served_all' : 'confirm_served')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.t('ok')),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }

    await context.read<KitchenController>().setStatusForLines(lineIds, chosen);
  }
}

class _OrderBlock extends StatelessWidget {
  const _OrderBlock({
    required this.order,
    required this.onHeaderTap,
    required this.onLineTap,
  });

  final KitchenOrder order;
  final VoidCallback onHeaderTap;
  final void Function(KitchenLine line) onLineTap;

  @override
  Widget build(BuildContext context) {
    final table = order.tableName.isEmpty ? '—' : order.tableName;
    final hall = order.hallName.isEmpty ? '' : ' · ${order.hallName}';
    final prefix = order.prefix.isEmpty ? order.headerId : order.prefix;

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: AppTheme.surface,
            child: InkWell(
              onTap: onHeaderTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${S.t('order')} $prefix',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${S.t('table')} $table$hall',
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      order.openedLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          for (final line in order.lines)
            Material(
              color: Colors.white,
              child: InkWell(
                onTap: () => onLineTap(line),
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppTheme.border, width: 1),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 8,
                          color: AppTheme.statusColor(line.status),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_qty(line.qty)}  ${line.name}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (line.comment.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    line.comment,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.muted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Center(
                            child: Text(
                              S.t('status_${line.status}'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.statusColor(line.status),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _qty(double q) {
    if (q == q.roundToDouble()) return q.toStringAsFixed(0);
    var s = q.toStringAsFixed(3);
    while (s.contains('.') && (s.endsWith('0') || s.endsWith('.'))) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }
}
