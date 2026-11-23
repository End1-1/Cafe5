import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kitchen_service_ready/app.dart';
import 'package:kitchen_service_ready/core/prefs.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final prefs = await AppPrefs.open();
  final info = await PackageInfo.fromPlatform();
  // Server check-app compares the first three segments to the registered version.
  prefs.appVersion = '${info.version}.${info.buildNumber}';
  runApp(KitchenApp(prefs: prefs));
}
