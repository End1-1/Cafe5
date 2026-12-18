import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:picassowaiter/bloc/app_bloc.dart';
import 'package:picassowaiter/model/model.dart';
import 'package:picassowaiter/screen/app.dart';
import 'package:picassowaiter/utils/prefs.dart';
import 'package:picassowaiter/utils/waiter_call.dart';
import 'package:picassowaiter/utils/waiter_cashbox.dart';
import 'package:picassowaiter/utils/waiter_dish_remove.dart';
import 'package:picassowaiter/utils/waiter_order_v2.dart';
import 'package:picassowaiter/utils/waiter_print_service.dart';
import 'package:picassowaiter/screen/flow/service_flow.dart';

part 'order.model.dart';

class WMOrder extends WMApp {
  late final OrderModel _model;
  final int? guests;
  final String? note;

  WMOrder({
    super.key,
    required super.model,
    required int table,
    this.guests,
    this.note,
  }) {
    _model = OrderModel(table, openGuests: guests, openNote: note);
  }

  OrderModel get orderModel => _model;

  Map<String, dynamic> popUnlock() => _popUnlockPayload();

  Map<String, dynamic> _popUnlockPayload() {
    return {
      'orderId': _model.order['f_id'] ?? '',
      'emptyOrder': _model.dishes.isEmpty,
    };
  }

  @override
  Widget? leadingButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        Navigator.pop(context, _popUnlockPayload());
      },
    );
  }

  @override
  List<Widget> actions() {
    return [
      IconButton(
          onPressed: printService, icon: const Icon(Icons.print_outlined)),
      IconButton(
          onPressed: () {
            Navigator.push(
              prefs.context(),
              MaterialPageRoute(builder: (_) => DishMenuScreen(host: this)),
            );
          }, icon: const Icon(Icons.menu_book_outlined)),
      IconButton(onPressed: _readQr, icon: const Icon(Icons.qr_code)),
    ];
  }

  @override
  String titleText() {
    return _model.tableName;
  }

  @override
  Widget body() {
    return OrderHome(order: this);
  }
}
