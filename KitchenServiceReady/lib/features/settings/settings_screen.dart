import 'package:flutter/material.dart';
import 'package:kitchen_service_ready/core/prefs.dart';
import 'package:kitchen_service_ready/features/auth/pin_screen.dart';
import 'package:kitchen_service_ready/l10n/strings.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.asRoot = false, this.bootError});

  final bool asRoot;
  final String? bootError;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _host;
  late final TextEditingController _poll;
  late bool _https;
  String? _message;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<AppPrefs>();
    _host = TextEditingController(text: prefs.serverHost);
    _poll = TextEditingController(text: '${prefs.pollSeconds}');
    _https = prefs.useHttps;
    _message = widget.bootError;
  }

  @override
  void dispose() {
    _host.dispose();
    _poll.dispose();
    super.dispose();
  }

  void _saveLocal() {
    final prefs = context.read<AppPrefs>();
    prefs.serverHost = _host.text;
    prefs.useHttps = _https;
    prefs.pollSeconds = int.tryParse(_poll.text.trim()) ?? 30;
  }

  void _save() {
    _saveLocal();
    setState(() => _message = S.t('save'));
  }

  void _goPin() {
    _saveLocal();
    if (widget.asRoot) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PinScreen()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  void _setLanguage(String code) {
    final prefs = context.read<AppPrefs>();
    final locale = context.read<LocaleController>();
    prefs.languageCode = code;
    locale.setCode(code);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<AppPrefs>();
    context.watch<LocaleController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('settings')),
        automaticallyImplyLeading: !widget.asRoot,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            S.t('language'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final code in AppLang.supported)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLang.displayName(code)),
              trailing: prefs.languageCode == code
                  ? const Icon(Icons.check, color: Colors.black)
                  : const SizedBox(width: 24),
              onTap: () => _setLanguage(code),
            ),
          const SizedBox(height: 16),
          Text(
            S.t('connection'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _host,
            decoration: InputDecoration(labelText: S.t('server_host')),
            autocorrect: false,
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(S.t('use_https')),
            value: _https,
            onChanged: (v) => setState(() => _https = v ?? true),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          TextField(
            controller: _poll,
            decoration: InputDecoration(labelText: S.t('poll_seconds')),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: Text(S.t('save')),
            ),
          ),
          if (widget.asRoot) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _goPin,
                child: Text(S.t('pin_title')),
              ),
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(_message!),
          ],
          const SizedBox(height: 24),
          Text(
            S.t('allowed_statuses'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final st in [1, 2, 3, 4])
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(S.t('status_$st')),
              value: prefs.statusEnabled(st),
              onChanged: (v) {
                prefs.setStatusEnabled(st, v ?? false);
                setState(() {});
              },
              controlAffinity: ListTileControlAffinity.leading,
            ),
        ],
      ),
    );
  }
}
