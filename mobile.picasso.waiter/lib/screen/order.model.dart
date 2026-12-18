part of 'order.dart';

class AppLoadOpenOrder extends AppEventLoading {
  AppLoadOpenOrder(
    super.text,
    super.route,
    super.data,
    super.callback,
    super.state,
  );
}

class AppLoadDishes extends AppEventLoading {
  AppLoadDishes() : super('', '', {}, null, AppStateDishes());
}

class AppOpenOrderState extends AppStateFinished {
  AppOpenOrderState({required super.data});
}

class AppStateDishes extends AppStateFinished {
  AppStateDishes() : super(data: null);
}

class OrderModel {
  static const show_part1 = 1;
  static const show_dishes = 2;

  late final int table;
  var tableName = '??';
  var locked = false;
  var showMenu = false;
  final menu = Menu();
  var currentMenuName = '';
  var currentPart1Filter = '';
  var currentPart2Filter = '';
  var showMode = show_part1;
  var order = <String, dynamic>{};
  final dishes = [];
  final int? openGuests;
  final String? openNote;
  var metaSaved = false;
  var currentGuest = 1;
  /// Drives menu panel rebuild (WMOrder is stateless; AppAnimateBloc alone is not enough).
  final menuTick = ValueNotifier<int>(0);

  void bumpMenu() => menuTick.value++;

  OrderModel(int t, {this.openGuests, this.openNote}) {
    table = t;
    refresh();
    if (menu.menu.isNotEmpty) {
      currentMenuName = '${menu.menu.entries.first.key}';
    }
  }

  void applyOrderFromApi(dynamic result) {
    final o = WaiterOrderV2.orderFromResponse(result);
    if (o == null) return;
    final om = Map<String, dynamic>.from(o);
    order = WaiterOrderV2.normalizeHeader(om);
    final next = WaiterOrderV2.dishesFromOrder(om);
    dishes
      ..clear()
      ..addAll(next);
  }

  void refresh() {
    WaiterCashbox.ensureSession().then((cashErr) {
      if (cashErr != null) {
        BlocProvider.of<AppBloc>(prefs.context()).add(AppEventError(cashErr));
        return;
      }
      BlocProvider.of<AppBloc>(prefs.context()).add(
        AppLoadOpenOrder(
          'Wait',
          WaiterOrderV2.routeOpenTable,
          WaiterOrderV2.withBillRound({
            'table': table,
            'locksrc': 'mobilewaiter-${prefs.getInt('userid')}',
            'create_empty': true,
            'cashbox_id': prefs.cashboxId(),
          }),
          (e, d) {
            locked = e;
            if (e) {
              return;
            }
            applyOrderFromApi(d);
            tableName = '${order['f_table_name'] ?? '??'}';
            persistOpenMeta();
            BlocProvider.of<AppBloc>(prefs.context()).add(AppLoadDishes());
          },
          AppOpenOrderState(data: null),
        ),
      );
    });
  }

  int get guestCount {
    final fd = WaiterOrderV2.parseJsonMap(order['_f_data'] ?? order['f_data']);
    var n = int.tryParse('${fd['f_guest_count'] ?? openGuests ?? 1}') ?? 1;
    for (final d in dishes) {
      if (d is! Map) continue;
      final g = int.tryParse('${d['f_guest_no']}') ?? 0;
      if (g > n) n = g;
    }
    return n < 1 ? 1 : n;
  }

  Future<void> persistOpenMeta() async {
    if (metaSaved) return;
    final id = '${order['f_id'] ?? ''}'.trim();
    if (id.isEmpty) return;
    final note = openNote?.trim() ?? '';
    final guests = openGuests ?? 0;
    if (note.isEmpty && guests <= 0) {
      metaSaved = true;
      return;
    }
    metaSaved = true;
    try {
      if (note.isNotEmpty) {
        final r = await WaiterCall.post(
          'engine/v2/waiter/order/set-header-comment',
          {'id': id, 'comment': note},
        );
        applyOrderFromApi(r);
      }
      if (guests > 0) {
        final r = await WaiterCall.post(
          'engine/v2/waiter/order/save-data',
          {
            'id': '${order['f_id'] ?? id}',
            'data': {'f_guest_count': guests},
          },
        );
        applyOrderFromApi(r);
      }
      BlocProvider.of<AppBloc>(prefs.context()).add(AppLoadDishes());
    } catch (_) {}
  }
}

extension WMEOrder on WMOrder {
  void showDishMenu() {
    if (_model.showMenu) {
      BlocProvider.of<AppAnimateBloc>(
        prefs.context(),
      ).add(AppAnimateEventHideMenu());
    } else {
      _model.showMode = OrderModel.show_part1;
      _model.currentPart2Filter = '';
      BlocProvider.of<AppAnimateBloc>(
        prefs.context(),
      ).add(AppAnimateEventShowMenu());
      _model.bumpMenu();
    }
    _model.showMenu = !_model.showMenu;
  }

  void _refreshMenuPanel() {
    _model.bumpMenu();
    if (_model.showMenu) {
      BlocProvider.of<AppAnimateBloc>(
        prefs.context(),
      ).add(AppAnimateEventShowMenu());
    }
  }

  void printService() => _printService(true);

  void printServiceStay() => _printService(false);

  void _printService(bool leaveAfterPrint) {
    final oid = _model.order['f_id'];
    if (oid == null || '$oid'.isEmpty) {
      return;
    }
    final state =
        int.tryParse('${_model.order['f_state'] ?? ''}') ?? 0;
    final route = state == WaiterPrintService.orderStatePreorder
        ? WaiterOrderV2.routePrintServicePreorder
        : WaiterOrderV2.routePrintServiceCheck;
    BlocProvider.of<AppBloc>(prefs.context()).add(
      AppLoadOpenOrder(
        'Wait',
        route,
        WaiterOrderV2.withBillRound({'header_id': oid}),
        (e, d) async {
          if (e) {
            return;
          }
          if (d is Map) {
            final doc = Map<String, dynamic>.from(d);
            _model.applyOrderFromApi(doc);
            final printErr = await WaiterPrintService.dispatchServiceCheck(doc);
            if (printErr != null && printErr.isNotEmpty) {
              if (!prefs.context().mounted) return;
              BlocProvider.of<AppBloc>(prefs.context())
                  .add(AppEventError(printErr));
              return;
            }
          }
          if (!prefs.context().mounted) return;
          if (leaveAfterPrint) {
            Navigator.pop(prefs.context(), _popUnlockPayload());
          } else {
            BlocProvider.of<AppBloc>(prefs.context()).add(AppLoadDishes());
          }
        },
        AppOpenOrderState(data: null),
      ),
    );
  }

  void topLevel() {
    _model.showMenu = true;
    _model.currentPart1Filter = '';
    _model.currentPart2Filter = '';
    _model.showMode = OrderModel.show_part1;
    _refreshMenuPanel();
  }

  void selectPart1(String part1) {
    if (_model.currentPart1Filter == part1 &&
        _model.showMode == OrderModel.show_dishes) {
      topLevel();
      return;
    }
    _model.currentPart1Filter = part1;
    _model.currentPart2Filter = '';
    _model.showMode = OrderModel.show_dishes;
    _model.showMenu = true;
    _refreshMenuPanel();
  }

  void filterDishes(String filter) {
    _model.currentPart2Filter = filter;
    _model.showMode = OrderModel.show_dishes;
    _model.showMenu = true;
    _refreshMenuPanel();
  }

  void addDish(dynamic e) {
    addConfiguredDish(Map<String, dynamic>.from(e as Map));
  }

  void addConfiguredDish(
    Map<String, dynamic> row, {
    int? guest,
    String? comment,
    List<Map<String, dynamic>>? modifiers,
    num? price,
    int? dishId,
    int? type,
    Map<String, dynamic>? extraData,
    bool bakeModifiers = false,
  }) {
    if (_model.locked) {
      BlocProvider.of<AppBloc>(
        prefs.context(),
      ).add(AppEventError(model.tr('View only')));
      return;
    }
    final line = Map<String, dynamic>.from(row);
    if (price != null) line['f_price'] = price;
    if (dishId != null) line['f_dish'] = dishId;
    if (type != null) line['f_type'] = type;
    final guestNo = guest ?? (_model.guestCount > 1 ? _model.currentGuest : null);
    final d = WaiterOrderV2.buildAddDishBody(
      menuOrLine: line,
      order: _model.order,
      table: _model.table,
      dishesCount: _model.dishes.length,
      qty: (line['f_qty'] as num?) ?? 1,
      emptyOrder: _model.dishes.isEmpty,
      guest: guestNo,
      comment: comment,
      modifiers: modifiers,
      extraData: extraData,
    );
    BlocProvider.of<AppBloc>(prefs.context()).add(
      AppLoadOpenOrder('Wait', WaiterOrderV2.routeAddDish, d, (err, data) async {
        if (err) {
          return;
        }
        _model.applyOrderFromApi(data);
        if (bakeModifiers && modifiers != null && modifiers.isNotEmpty && data is Map) {
          final id = '${data['focused_dish'] ?? ''}';
          if (id.isNotEmpty) {
            try {
              final r = await WaiterCall.post(
                'engine/v2/waiter/order/set-dish-modifiers',
                {
                  'id': id,
                  'modifiers': modifiers,
                  'bill_round_to': WaiterOrderV2.billRoundTo(),
                },
              );
              _model.applyOrderFromApi(r);
            } catch (ex) {
              BlocProvider.of<AppBloc>(prefs.context()).add(AppEventError('$ex'));
            }
          }
        }
        BlocProvider.of<AppBloc>(prefs.context()).add(AppLoadDishes());
      }, AppOpenOrderState(data: null)),
    );
  }

  void removeDish(String id) {
    if (_model.locked) {
      BlocProvider.of<AppBloc>(
        prefs.context(),
      ).add(AppEventError(model.tr('View only')));
      return;
    }
    final e = _model.dishes.cast<Map>().firstWhere(
          (element) => '${element['f_id']}' == id,
          orElse: () => <String, dynamic>{},
        );
    if (e.isEmpty) return;

    final row = Map<String, dynamic>.from(e);
    final ctx = prefs.context();
    WaiterDishRemove.run(
      model: model,
      order: _model.order,
      dish: row,
      onSuccess: (response) {
        _model.applyOrderFromApi(response);
        BlocProvider.of<AppBloc>(ctx).add(AppLoadDishes());
      },
      onError: (message) {
        BlocProvider.of<AppBloc>(ctx).add(AppEventError(message));
      },
    );
  }

  void setLineQty(Map<String, dynamic> row, num qty) {
    _applyQtyChange(row, qty);
  }

  void changeQty(dynamic ddd) {
    final row = Map<String, dynamic>.from(ddd as Map);
    final state = row['f_state'] is int
        ? row['f_state'] as int
        : int.tryParse('${row['f_state']}') ?? 0;
    if (state != WaiterOrderV2.dishStateOk) {
      return;
    }
    final _controller = TextEditingController();
    var alert = AlertDialog(
      title: Text('${row['f_name']}'),
      content: TextField(
        style: const TextStyle(decoration: TextDecoration.none),
        maxLines: 1,
        keyboardType: TextInputType.number,
        autofocus: true,
        enabled: true,
        onSubmitted: (String text) {
          var qty = double.tryParse(text) ?? 1;
          Navigator.pop(prefs.context(), qty);
        },
        controller: _controller,
        decoration: InputDecoration(
          errorStyle: const TextStyle(color: Colors.redAccent),
          border: UnderlineInputBorder(
            borderSide: const BorderSide(
              color: Color.fromRGBO(40, 40, 40, 1.0),
            ),
            borderRadius: BorderRadius.circular(10.0),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: const BorderSide(
              color: Color.fromRGBO(40, 40, 40, 1.0),
            ),
            borderRadius: BorderRadius.circular(10.0),
          ),
          disabledBorder: UnderlineInputBorder(
            borderSide: const BorderSide(
              color: Color.fromRGBO(40, 40, 40, 1.0),
            ),
            borderRadius: BorderRadius.circular(10.0),
          ),
          prefixIcon: const Icon(Icons.playlist_add, size: 18.0),
        ),
      ),
    );

    showDialog(
      context: prefs.context(),
      builder: (context) {
        return alert;
      },
    ).then((value) {
      if (value != null && value > 0) {
        _applyQtyChange(row, value as num);
      }
    });
  }

  void changeQty1(dynamic e) {
    final row = Map<String, dynamic>.from(e as Map);
    final state = row['f_state'] is int
        ? row['f_state'] as int
        : int.tryParse('${row['f_state']}') ?? 0;
    if (state != WaiterOrderV2.dishStateOk) {
      return;
    }
    // Printed line: +1 means one new line / one package copy (desktop getQty=1).
    if (WaiterOrderV2.isPrintedDishRow(row)) {
      _applyQtyChange(row, 1);
      return;
    }
    final qty = ((row['f_qty1'] as num?) ?? 0) + 1;
    _applyQtyChange(row, qty);
  }

  void _applyQtyChange(Map<String, dynamic> row, num newQty) {
    if (newQty <= 0) {
      return;
    }
    final type = row['f_type'] is int
        ? row['f_type'] as int
        : int.tryParse('${row['f_type']}') ?? 0;
    final printed = WaiterOrderV2.isPrintedDishRow(row);

    if (type == WaiterOrderV2.goodsTypePackage) {
      if (printed) {
        _duplicatePrintedPackage(row, newQty);
      } else {
        _setDishQty(row, newQty);
      }
      return;
    }

    if (printed) {
      _addPrintedQtyAsNewLine(row, newQty);
      return;
    }

    final emarks = row['f_emarks'];
    if (emarks != null && '$emarks'.trim().isNotEmpty) {
      BlocProvider.of<AppBloc>(prefs.context()).add(
        AppEventError(
          model.tr('The quantity of dishes with remarks cannot be changed'),
        ),
      );
      return;
    }
    _setDishQty(row, newQty);
  }

  void _duplicatePrintedPackage(Map<String, dynamic> row, num qty) {
    final copies = qty.floor().clamp(1, 50);
    final body = WaiterOrderV2.withBillRound({
      'header_id': _model.order['f_id'],
      'package_id': row['f_id'],
      'copies': copies,
      'cashbox_id': prefs.cashboxId(),
      'create_process': WaiterOrderV2.createProcess(),
    });
    BlocProvider.of<AppBloc>(prefs.context()).add(
      AppLoadOpenOrder(
        'Wait',
        WaiterOrderV2.routeDuplicatePrintedPackage,
        body,
        (err, d) {
          if (err) return;
          _model.applyOrderFromApi(d);
          BlocProvider.of<AppBloc>(prefs.context()).add(AppLoadDishes());
        },
        AppOpenOrderState(data: null),
      ),
    );
  }

  void _addPrintedQtyAsNewLine(Map<String, dynamic> row, num qty) {
    // Desktop: add a new unprinted line after a printed one (shift_rows).
    final menu = _model.menu.firstDishOfId(
          _model.currentMenuName,
          row['f_dish'],
        ) ??
        <String, dynamic>{};
    final source = Map<String, dynamic>.from(menu.isNotEmpty ? menu : row);
    source['f_dish'] = row['f_dish'];
    source['f_name'] = row['f_name'];
    source['f_type'] = row['f_type'];
    source['f_price'] = row['f_price'];
    source['f_store'] = row['f_store'];
    source['f_print1'] = row['f_print1'];
    source['f_print2'] = row['f_print2'];
    source['f_parent'] = row['f_parent'];
    source['f_row'] = row['f_row'];
    source['f_service'] = row['f_service'];
    source['f_discount'] = row['f_discount'];
    if (menu['_f_data'] != null || menu['f_data'] != null) {
      source['f_data'] = menu['f_data'] ?? menu['_f_data'];
    } else {
      source['f_data'] = row['_f_data'];
    }

    final body = WaiterOrderV2.buildAddDishBody(
      menuOrLine: source,
      order: _model.order,
      table: _model.table,
      dishesCount: _model.dishes.length,
      qty: qty,
      parent: '${row['f_parent'] ?? ''}',
      shiftRows: true,
      emptyOrder: false,
    );
    BlocProvider.of<AppBloc>(prefs.context()).add(
      AppLoadOpenOrder('Wait', WaiterOrderV2.routeAddDish, body, (err, d) {
        if (err) return;
        _model.applyOrderFromApi(d);
        BlocProvider.of<AppBloc>(prefs.context()).add(AppLoadDishes());
      }, AppOpenOrderState(data: null)),
    );
  }

  void _setDishQty(Map<String, dynamic> row, num newQty) {
    final oldQty = (row['f_qty1'] as num?) ?? 0;
    final fd = Map<String, dynamic>.from(
      (row['_f_data'] as Map?)?.cast<String, dynamic>() ?? {},
    );
    final emarks = row['f_emarks'];
    final body = WaiterOrderV2.withBillRound({
      'id': row['f_id'],
      'remove_emarks': emarks != null && '$emarks'.isNotEmpty,
      'dish': row['f_dish'],
      'dish_name': row['f_name'],
      'new_qty': newQty.toDouble(),
      'new_state': WaiterOrderV2.dishStateOk,
      'data': fd,
      'order_id': _model.order['f_id'],
      'restore_stoplist': -1,
    });
    final deltaStop = oldQty - newQty.toDouble();
    if (deltaStop > 0) {
      body['restore_stoplist'] = deltaStop;
    }
    BlocProvider.of<AppBloc>(prefs.context()).add(
      AppLoadOpenOrder('Wait', WaiterOrderV2.routeSetDishQty, body, (err, d) {
        if (err) {
          return;
        }
        _model.applyOrderFromApi(d);
        BlocProvider.of<AppBloc>(prefs.context()).add(AppLoadDishes());
      }, AppOpenOrderState(data: null)),
    );
  }

  void _readQr() async {
    var v = await nav.readBarcode();

    if (v != null) {
      var barcode = '';
      String? emarks;
      if (v.length == 13 || v.length == 8) {
        barcode = v;
      } else if (v.length > 28) {
        emarks = v;
        if (v.substring(0, 6) == '000000') {
          barcode = v.substring(3, 11);
        } else if (v.substring(0, 3) == '010') {
          if (v.substring(0, 8) == '01000000') {
            barcode = v.substring(8, 16);
          } else {
            barcode = v.substring(3, 16);
          }
        }
      }
      if (barcode.isEmpty) {
        if (kDebugMode) {
          print('wrong barcode 1, $v');
        }
        BlocProvider.of<AppBloc>(prefs.context()).add(
          AppEventError(locale().wrongBarcode + '\r\n' + v + '\r\n' + barcode),
        );
        return;
      }

      final dish = _model.menu.firstDishOfBarcode(
        _model.currentMenuName,
        barcode,
      );
      if (dish == null) {
        if (kDebugMode) {
          print('wrong barcode 2, $v $barcode');
        }
        BlocProvider.of<AppBloc>(prefs.context()).add(
          AppEventError(locale().wrongBarcode + '\r\n' + v + '\r\n' + barcode),
        );
        return;
      }
      // Same as desktop: put emarks into line data; server rejects duplicates.
      if (emarks != null && emarks.isNotEmpty) {
        dish['f_emarks'] = emarks;
      }
      addDish(dish);
    }
  }
}
