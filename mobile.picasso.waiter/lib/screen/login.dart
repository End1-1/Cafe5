import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:picassowaiter/bloc/app_bloc.dart';
import 'package:picassowaiter/bloc/app_cubits.dart';
import 'package:picassowaiter/model/model.dart';
import 'package:picassowaiter/screen/dashboard.dart';
import 'package:picassowaiter/theme/ui_text.dart';
import 'package:picassowaiter/theme/waiter_colors.dart';
import 'package:picassowaiter/ui/waiter_chrome.dart';
import 'package:picassowaiter/utils/waiter_auth.dart';

/// Stage 2 — waiter PIN ([DlgScreen]). Stage 1 already done in [InitAppBloc].
class WMLogin extends StatefulWidget {
  final WMModel model;

  const WMLogin(this.model, {super.key});

  @override
  State<WMLogin> createState() => _WMLoginState();
}

class _WMLoginState extends State<WMLogin> {
  String _pin = '';

  void _appendDigit(String d) {
    setState(() => _pin += d);
  }

  void _clearPin() {
    setState(() => _pin = '');
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submitPin() async {
    final pin = _pin;
    _clearPin();
    if (pin.isEmpty) return;

    context.read<AppLoadingCubit>().change(AppLoadingState.loading);

    if (!WaiterAuth.isProgramReady) {
      final boot = await WaiterAuth.startupProgramSession();
      if (!mounted) return;
      if (boot != null && boot.isNotEmpty) {
        context.read<AppLoadingCubit>().change(AppLoadingState.idle);
        BlocProvider.of<AppBloc>(context).add(AppEventError(boot));
        return;
      }
    }

    final pinErr = await WaiterAuth.pinLogin(pin);
    if (!mounted) return;
    if (pinErr != null && pinErr.isNotEmpty) {
      context.read<AppLoadingCubit>().change(AppLoadingState.idle);
      BlocProvider.of<AppBloc>(context).add(AppEventError(pinErr));
      return;
    }

    final cashErr = await WaiterAuth.finishWaiterLogin();
    if (!mounted) return;

    context.read<AppLoadingCubit>().change(AppLoadingState.idle);

    if (cashErr != null && cashErr.isNotEmpty) {
      WaiterAuth.clearWaiterSession();
      BlocProvider.of<AppBloc>(context).add(AppEventError(cashErr));
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => WMDashboard(model: widget.model)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        return Container(
          color: WaiterColors.surface,
          child: Column(
            children: [
              Container(
                height: 28,
                decoration: BoxDecoration(gradient: WaiterColors.header),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                  children: [
                    Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Column(
                          children: [
                            const WaiterMark(),
                            const SizedBox(height: 4),
                            Text(
                              UiText.t('Waiter PIN'),
                              style: TextStyle(
                                color: WaiterColors.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _pinDots(),
                            const SizedBox(height: 12),
                            _pinPad(),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => widget.model.navigation
                                  .openConnectionSettings(context),
                              icon: Icon(Icons.info_outline, color: WaiterColors.primary, size: 18),
                              label: Text(
                                UiText.t('Connection settings'),
                                style: TextStyle(color: WaiterColors.ink.withValues(alpha: 0.7)),
                              ),
                            ),
                            if (state is AppStateError) ...[
                              const SizedBox(height: 8),
                              Text(
                                state.text,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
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
      },
    );
  }

  Widget _pinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _pin.length ? WaiterColors.ink : const Color(0xFFD5DDD8),
            ),
          ),
      ],
    );
  }

  Widget _key(String label, VoidCallback onTap, {Color? fill, Color? fg}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: fill ?? WaiterColors.mint,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 58,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: label.length > 1 ? 18 : 26,
                    fontWeight: FontWeight.w700,
                    color: fg ?? WaiterColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pinPad() {
    return Column(
      children: [
        Row(children: [
          _key('1', () => _appendDigit('1')),
          _key('2', () => _appendDigit('2')),
          _key('3', () => _appendDigit('3')),
        ]),
        Row(children: [
          _key('4', () => _appendDigit('4')),
          _key('5', () => _appendDigit('5')),
          _key('6', () => _appendDigit('6')),
        ]),
        Row(children: [
          _key('7', () => _appendDigit('7')),
          _key('8', () => _appendDigit('8')),
          _key('9', () => _appendDigit('9')),
        ]),
        Row(children: [
          _key('C', _clearPin, fill: WaiterColors.cream),
          _key('0', () => _appendDigit('0')),
          _key('⌫', _backspace, fill: const Color(0xFFE6EBE8)),
        ]),
        const SizedBox(height: 8),
        WaiterPrimaryButton(label: UiText.t('Enter'), onPressed: _submitPin),
      ],
    );
  }
}
