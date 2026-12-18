import 'package:flutter/material.dart';
import 'package:picassowaiter/bloc/app_bloc.dart';
import 'package:picassowaiter/bloc/app_cubits.dart';
import 'package:picassowaiter/model/model.dart';
import 'package:picassowaiter/theme/ui_text.dart';
import 'package:picassowaiter/theme/waiter_colors.dart';
import 'package:picassowaiter/ui/waiter_chrome.dart';
import 'package:picassowaiter/utils/prefs.dart';
import 'package:picassowaiter/utils/styles.dart';
import 'package:picassowaiter/utils/waiter_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';

/// Connection settings only — not waiter sign-in. Same as PC connection dialog.
class WMConfig extends WMApp {
  WMConfig({super.key, required super.model});

  @override
  String titleText() => model.tr('Connection settings');

  @override
  Widget? leadingButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => Navigator.pop(context),
    );
  }

  @override
  List<Widget> actions() => [];

  @override
  Widget body() {
    return _ConnectionSettingsBody(model: model);
  }
}

class _ConnectionSettingsBody extends StatefulWidget {
  final WMModel model;

  const _ConnectionSettingsBody({required this.model});

  @override
  State<_ConnectionSettingsBody> createState() =>
      _ConnectionSettingsBodyState();
}

class _ConnectionSettingsBodyState extends State<_ConnectionSettingsBody> {
  Future<void> _saveAndClose() async {
    final model = widget.model;
    model.saveServerConfig();
    if (!WaiterAuth.isConnectionConfigured()) {
      BlocProvider.of<AppBloc>(prefs.context()).add(
        AppEventError(model.tr('Fill server, login and password')),
      );
      return;
    }

    prefs.context().read<AppLoadingCubit>().change(AppLoadingState.loading);
    final err = await WaiterAuth.startupProgramSession();
    prefs.context().read<AppLoadingCubit>().change(AppLoadingState.idle);

    if (err != null && err.isNotEmpty) {
      BlocProvider.of<AppBloc>(prefs.context()).add(AppEventError(err));
      return;
    }
    if (prefs.context().mounted) {
      Navigator.pop(prefs.context(), true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Styling.columnSpacingWidget(),
          Text(
            UiText.t('Service account hint'),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          Styling.columnSpacingWidget(),
          const LanguagePicker(),
          Styling.columnSpacingWidget(),
          WMCheckbox(model.tr('Stay in'), (b) {
            prefs.setBool('stayloggedin', b ?? false);
          }, prefs.getBool('stayloggedin') ?? false),
          Styling.columnSpacingWidget(),
          Styling.textFormField(
            model.serverTextController,
            model.tr('Server address'),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                model.applyTestServer();
                setState(() {});
              },
              icon: const Icon(Icons.cloud_outlined, size: 18),
              label: Text(
                '${model.tr('Test server')}: ${Prefs.defaultServerAddress}',
              ),
            ),
          ),
          Styling.columnSpacingWidget(),
          Styling.textFormField(
            model.serverUserTextController,
            model.tr('Login'),
          ),
          Styling.columnSpacingWidget(),
          Styling.textFormFieldPassword(
            model.serverPasswordTextController,
            model.tr('Password'),
          ),
          Styling.columnSpacingWidget(),
          Row(
            children: [
              Expanded(
                child: _HttpRadioGroup(
                  key: ValueKey(prefs.useHttps()),
                ),
              ),
            ],
          ),
          Styling.columnSpacingWidget(),
          Center(
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: WaiterColors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _saveAndClose,
              child: Text(model.tr('Save')),
            ),
          ),
          Center(
            child: Styling.textButton(
              model.registerOnServer,
              model.tr('Test login on server'),
            ),
          ),
          Row(
            children: [
              Expanded(child: Styling.textCenter(prefs.string('appversion'))),
            ],
          ),
        ],
      ),
    );
  }
}

class _HttpRadioGroup extends StatefulWidget {
  const _HttpRadioGroup({super.key});

  @override
  State<_HttpRadioGroup> createState() => _HttpRadioGroupState();
}

class _HttpRadioGroupState extends State<_HttpRadioGroup> {
  @override
  Widget build(BuildContext context) {
    final https = prefs.useHttps();
    return Row(
      children: [
        Expanded(
          child: RadioListTile<bool>(
            title: const Text('http'),
            value: false,
            groupValue: https,
            onChanged: (value) {
              prefs.setBool('https', false);
              setState(() {});
            },
          ),
        ),
        Expanded(
          child: RadioListTile<bool>(
            title: const Text('https'),
            value: true,
            groupValue: https,
            onChanged: (value) {
              prefs.setBool('https', true);
              setState(() {});
            },
          ),
        ),
      ],
    );
  }
}
