import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kitchen_service_ready/core/api_client.dart';
import 'package:kitchen_service_ready/core/app_navigator.dart';
import 'package:kitchen_service_ready/core/auth.dart';
import 'package:kitchen_service_ready/core/prefs.dart';
import 'package:kitchen_service_ready/core/theme.dart';
import 'package:kitchen_service_ready/features/auth/pin_screen.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_screen.dart';
import 'package:kitchen_service_ready/features/settings/settings_screen.dart';
import 'package:kitchen_service_ready/l10n/strings.dart';
import 'package:provider/provider.dart';

class KitchenApp extends StatelessWidget {
  const KitchenApp({super.key, required this.prefs});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: prefs),
        ChangeNotifierProvider(
          create: (_) {
            final locale = LocaleController(prefs.languageCode);
            S.bind(locale);
            return locale;
          },
        ),
        Provider(create: (_) => ApiClient(prefs)),
        ProxyProvider<ApiClient, KitchenAuth>(
          update: (context, api, previous) => KitchenAuth(prefs, api),
        ),
      ],
      child: Consumer<LocaleController>(
        builder: (context, localeCtrl, _) {
          return MaterialApp(
            navigatorKey: AppNavigator.key,
            title: S.t('app_title'),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: localeCtrl.locale,
            supportedLocales: const [
              Locale('hy'),
              Locale('ru'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const _BootGate(),
          );
        },
      ),
    );
  }
}

class _BootGate extends StatelessWidget {
  const _BootGate();

  @override
  Widget build(BuildContext context) {
    final prefs = context.read<AppPrefs>();
    if (!prefs.isConnectionConfigured) {
      return const SettingsScreen(asRoot: true);
    }
    if (prefs.stayLoggedIn && prefs.staffToken.isNotEmpty) {
      return const KitchenScreen();
    }
    return const PinScreen();
  }
}
