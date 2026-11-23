import 'package:flutter/material.dart';
import 'package:kitchen_service_ready/core/api_client.dart';
import 'package:kitchen_service_ready/core/auth.dart';
import 'package:kitchen_service_ready/core/prefs.dart';
import 'package:kitchen_service_ready/core/theme.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_screen.dart';
import 'package:kitchen_service_ready/features/settings/settings_screen.dart';
import 'package:kitchen_service_ready/l10n/strings.dart';
import 'package:provider/provider.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  String? _error;
  bool _busy = false;

  void _append(String d) {
    if (_busy) return;
    setState(() {
      _pin += d;
      _error = null;
    });
  }

  void _backspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _clear() {
    if (_busy) return;
    setState(() {
      _pin = '';
      _error = null;
    });
  }

  Future<void> _submit() async {
    final pin = _pin;
    _clear();
    if (pin.isEmpty) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final auth = context.read<KitchenAuth>();
      await auth.pinLogin(pin);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const KitchenScreen()),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('app_title')),
        actions: [
          IconButton(
            tooltip: S.t('settings'),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    S.t('pin_title'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 36,
                    child: Text(
                      List.filled(_pin.length, '●').join(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 28, letterSpacing: 8),
                    ),
                  ),
                  if (_busy) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(minHeight: 2),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _pad(),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(S.t('stay_logged_in')),
                    value: context.watch<AppPrefs>().stayLoggedIn,
                    onChanged: (v) {
                      context.read<AppPrefs>().stayLoggedIn = v ?? false;
                      setState(() {});
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pad() {
    Widget key(String label, VoidCallback onTap, {Color? bg, Color? fg}) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Material(
            color: bg ?? AppTheme.surface,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 56,
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: label.length > 1 ? 16 : 24,
                      fontWeight: FontWeight.w700,
                      color: fg ?? AppTheme.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget row(List<Widget> keys) => Row(children: keys);

    return Column(
      children: [
        row([
          key('1', () => _append('1')),
          key('2', () => _append('2')),
          key('3', () => _append('3')),
        ]),
        row([
          key('4', () => _append('4')),
          key('5', () => _append('5')),
          key('6', () => _append('6')),
        ]),
        row([
          key('7', () => _append('7')),
          key('8', () => _append('8')),
          key('9', () => _append('9')),
        ]),
        row([
          key('C', _clear, bg: const Color(0xFFE8E8E8)),
          key('0', () => _append('0')),
          key('⌫', _backspace, bg: const Color(0xFFE8E8E8)),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _busy ? null : _submit,
            child: Text(S.t('ok')),
          ),
        ),
      ],
    );
  }
}
