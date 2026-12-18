part of 'dashboard.dart';

extension WaiterDashboard on WMDashboard {
  void getDashboardWaiter() {
    final ctx = prefs.context();
    ctx.read<AppLoadingCubit>().change(AppLoadingState.loading);
    Future(() async {
      final hallRes = await HttpQuery(WaiterInitV2.routeHallGet).request({});
      if (hallRes['status'] != 1) {
        ctx.read<AppLoadingCubit>().change(AppLoadingState.idle);
        if (!ctx.mounted) return;
        BlocProvider.of<AppBloc>(ctx).add(
          AppEventError('${hallRes['data'] ?? hallRes}'),
        );
        return;
      }
      WaiterInitV2.applyHall(
        hallRes['data'] ?? hallRes,
        halls: _model.halls,
        tables: _model.tables,
        openTables: _model.openTables,
        filteredTables: _model.filteredTables,
      );
      final menuRes = await HttpQuery(WaiterInitV2.routeMenuGet).request({});
      ctx.read<AppLoadingCubit>().change(AppLoadingState.idle);
      if (!ctx.mounted) return;
      if (menuRes['status'] != 1) {
        BlocProvider.of<AppBloc>(ctx).add(
          AppEventError('${menuRes['data'] ?? menuRes}'),
        );
        return;
      }
      Menu().buildFromV2(menuRes['data'] ?? menuRes);
      BlocProvider.of<AppBloc>(ctx).add(AppEventLoading(
        '',
        '',
        {},
        (_, __) {},
        AppStateDashboard(data: _model),
      ));
    });
  }

  Widget bodyWaiter() {
    return BlocBuilder<AppBloc, AppState>(
        buildWhen: (p, c) => c is AppStateDashboard,
        builder: (builder, state) {
          if (state is! AppStateDashboard) {
            return Container();
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: UiText.t('Search table'),
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onChanged: (v) {
                    _model.tableQuery = v.trim().toLowerCase();
                    filterTables(_model.hallFilter);
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _hallChip(model.tr('All'), 0),
                    _hallChip(model.tr('My'), -1),
                    for (final f in _model.halls) _hallChip('${f['f_name']}', f['f_id']),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [...hallWidget()],
                  ),
                ),
              ),
            ],
          );
        });
  }

  Widget _hallChip(String label, dynamic id) {
    final selected = '${_model.hallFilter}' == '$id' || (_model.hallFilter == 0 && id == 0);
    final hid = id is int ? id : int.tryParse('$id') ?? 0;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: WaiterColors.mintDeep,
        labelStyle: TextStyle(
          color: selected ? Colors.white : WaiterColors.ink,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => filterTables(hid),
      ),
    );
  }

  void filterTables(int hallid) {
    _model.hallFilter = hallid;
    BlocProvider.of<AppBloc>(prefs.context()).add(AppEventLoading(
        model.tr('Wait'),
        '',
        {},
        (p0, p1) => null,
        AppStateDashboard(data: _model)));
  }

  List<Widget> hallWidget() {
    if (_model.hallFilter < 0) {
      return [
        Align(
            alignment: Alignment.topLeft,
            child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.start,
                runAlignment: WrapAlignment.start,
                alignment: WrapAlignment.start,
                children: tablesWidgets(-1)))
      ];
    }
    final hl = _model.hallFilter > 0
        ? _model.halls.where((element) => element['f_id'] == _model.hallFilter)
        : _model.halls;

    return [
      for (final h in hl) ...[
        Row(children: [Styling.text(h['f_name'])]),
        const Divider(),
        Align(
            alignment: Alignment.topLeft,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.start,
              runAlignment: WrapAlignment.start,
              alignment: WrapAlignment.start,
              children: tablesWidgets(h['f_id']),
            ))
      ]
    ];
  }

  Color tableColor(dynamic table) {
    final data = WaiterOrderV2.parseJsonMap(table['f_data']);
    final reserved = data['f_reserved'] == 1 || data['f_reserved'] == true || '${data['f_reserved']}' == '1';
    if (reserved && !_model.openTables.containsKey(table['f_id'])) {
      return WaiterColors.reserved;
    }
    if (_model.openTables.containsKey(table['f_id'])) {
      final o = _model.openTables[table['f_id']];
      final signals = table['f_guest_signals'];
      final bill = (o['f_precheck'] ?? 0) > 0 ||
          (signals is List && signals.map((e) => '$e').contains('bill'));
      if (bill) return WaiterColors.bill;
      return WaiterColors.mintDeep;
    }
    return WaiterColors.mint;
  }

  bool _onDark(dynamic table) => tableColor(table) == WaiterColors.mintDeep;

  String _tableSubtitle(dynamic t) {
    if (!_model.openTables.containsKey(t['f_id'])) {
      if (tableColor(t) == WaiterColors.reserved) return UiText.t('Reserved');
      return UiText.t('Available');
    }
    final o = _model.openTables[t['f_id']];
    if ((o['f_precheck'] ?? 0) > 0) return UiText.t('Bill asked');
    final data = WaiterOrderV2.parseJsonMap(t['f_data']);
    final g = data['f_guest_count'];
    if (g != null && '$g'.isNotEmpty && '$g' != '0' && '$g' != 'null') {
      return '$g ${UiText.t('guests')}';
    }
    return '${o['f_staffname'] ?? ''}';
  }

  Future<void> _openTable(dynamic t) async {
    final state = int.tryParse('${t['f_table_state']}') ?? 1;
    int? guests;
    String? note;
    if (state < 2) {
      final result = await Navigator.push<Map<String, dynamic>>(
        prefs.context(),
        MaterialPageRoute(
          builder: (_) => OpenGuestsScreen(tableName: '${t['f_name']}'),
        ),
      );
      if (result == null) return;
      guests = int.tryParse('${result['guests']}');
      note = '${result['note'] ?? ''}';
    }
    final id = int.tryParse('${t['f_id']}') ?? 0;
    model.navigation
        .openWaiterTable(id, guests: guests, note: note)
        .then((value) => unlockTable(id, value));
  }

  dynamic orderValue(dynamic table, String key) {
    if (_model.openTables.containsKey(table['f_id'])) {
      final o = _model.openTables[table['f_id']];
      return o[key] ?? '???';
    }
    return '';
  }

  List<dynamic> myTables() {
    final l = [];
    for (final t in _model.tables) {
      if (_model.openTables.containsKey(t['f_id'])) {
        final o = _model.openTables[t['f_id']];
        if (o['f_staff'] == prefs.getInt('userid')) {
          l.add(t);
        }
      }
    }
    return l;
  }

  List<Widget> tablesWidgets(int hall) {
    final tl = hall < 0 ? myTables() : (_model.filteredTables[hall] ?? []);
    final q = _model.tableQuery;
    final shown = q.isEmpty
        ? tl
        : tl.where((t) => '${t['f_name']}'.toLowerCase().contains(q)).toList();
    return [
      for (final t in shown) ...[
        InkWell(
            onTap: () => _openTable(t),
            child: Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: tableColor(t),
              ),
              height: 96,
              width: 104,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${t['f_name']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _onDark(t) ? Colors.white : WaiterColors.ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _tableSubtitle(t),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: _onDark(t) ? Colors.white70 : WaiterColors.ink.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ))
      ]
    ];
  }

  void unlockTable(int id, [dynamic popResult]) {
    var orderId = '';
    var emptyOrder = true;
    if (popResult is Map) {
      orderId = '${popResult['orderId'] ?? ''}';
      final eo = popResult['emptyOrder'];
      if (eo is bool) {
        emptyOrder = eo;
      }
    }
    BlocProvider.of<AppBloc>(prefs.context()).add(AppEventLoading(
        'Wait',
        WaiterOrderV2.routeUnlockTable,
        {
          'table': id,
          'locksrc': 'mobilewaiter-${prefs.getInt('userid')}',
          'id': orderId,
          'empty_order': emptyOrder,
        },
        (e, d) {
          if (e) {
            return;
          }
        },
        AppStateDashboard(data: model)));
  }
}
