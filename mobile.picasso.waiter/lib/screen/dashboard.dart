import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:picassowaiter/bloc/app_bloc.dart';
import 'package:picassowaiter/bloc/app_cubits.dart';
import 'package:picassowaiter/bloc/question_bloc.dart';
import 'package:picassowaiter/model/model.dart';
import 'package:picassowaiter/utils/calendar.dart';
import 'package:picassowaiter/utils/http_query.dart';
import 'package:picassowaiter/utils/prefs.dart';
import 'package:picassowaiter/utils/styles.dart';
import 'package:picassowaiter/utils/waiter_init_v2.dart';
import 'package:picassowaiter/utils/waiter_order_v2.dart';

import 'package:picassowaiter/screen/flow/house_flow.dart';
import 'package:picassowaiter/theme/ui_text.dart';
import 'package:picassowaiter/theme/waiter_colors.dart';
import 'package:picassowaiter/ui/waiter_chrome.dart';
import 'app.dart';

part 'dashboard.model.dart';
part 'dashboard.waiter.dart';

class WMDashboard extends WMApp {
  final _model = DashboardModel();

  WMDashboard({super.key, required super.model}) {
    getDashboard();
  }

  @override
  Widget? leadingButton(BuildContext context) {
    return null;
  }

  @override
  String titleText() {
    return UiText.t('Tables');
  }

  @override
  List<Widget> actions() {
    return [
      IconButton(onPressed: getDashboard, icon: const Icon(Icons.refresh, color: Colors.white)),
      IconButton(
        onPressed: () => showWaiterSheet(prefs.context(), model, onSync: getDashboard),
        icon: const Icon(Icons.menu, color: Colors.white),
      ),
    ];
  }

  @override
  Widget? bottomBar(BuildContext context) {
    return const WaiterBottomNav(index: 0);
  }

  @override
  List<Widget> menuWidgets() {
    return [
      Styling.menuButton(() {
        final ctx = prefs.maybeContext;
        if (ctx != null) {
          model.navigation.openConnectionSettings(ctx);
        }
      }, 'config', model.tr('Configuration')),
      Styling.menuButton(model.navigation.logout, 'logout', model.tr('Logout')),
    ];
  }

  @override
  Widget body() {
    return bodyWaiter();
  }
}
