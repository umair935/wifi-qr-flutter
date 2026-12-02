import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/network_store.dart';
import '../wifi_config.dart';
import 'qr_screen.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.store, this.initial});

  final NetworkStore store;
  final WifiConfig? initial;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final TextEditingController _ssid = TextEditingController(text: widget.initial?.ssid ?? '');
  late final TextEditingController _password = TextEditingController(text: widget.initial?.password ?? '');
  late WifiSecurity _security = widget.initial?.security ?? WifiSecurity.wpa;
  late bool _hidden = widget.initial?.hidden ?? false;
  bool _showPassword = false;

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  WifiConfig get _config => WifiConfig(
        ssid: _ssid.text.trim(),
        password: _security == WifiSecurity.none ? '' : _password.text,
        security: _security,
        hidden: _hidden,
      );

  Future<void> _save() async {
    final config = _config;
    if (config.validate() != null) return;
    final previous = widget.initial;
    if (previous != null && previous.ssid != config.ssid) await widget.store.remove(previous);
    await widget.store.save(config);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (context) => QrScreen(store: widget.store, config: config)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = _config;
    final problem = config.validate();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'New QR code' : 'Edit network'),
        actions: [TextButton(onPressed: problem == null ? _save : null, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _ssid,
            autofocus: widget.initial == null,
            decoration: const InputDecoration(labelText: 'Network name (SSID)'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          SegmentedButton<WifiSecurity>(
            segments: const [
              ButtonSegment(value: WifiSecurity.wpa, label: Text('WPA')),
              ButtonSegment(value: WifiSecurity.wep, label: Text('WEP')),
              ButtonSegment(value: WifiSecurity.none, label: Text('None')),
            ],
            selected: {_security},
            onSelectionChanged: (s) => setState(() => _security = s.first),
          ),
          if (_security != WifiSecurity.none) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              obscureText: !_showPassword,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                  icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hidden network'),
            subtitle: const Text('Turn on if the network does not broadcast its name'),
            value: _hidden,
            onChanged: (v) => setState(() => _hidden = v),
          ),
          const SizedBox(height: 16),
          Center(
            child: problem == null
                ? Container(
                    key: const ValueKey('preview'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: QrImageView(data: config.toQrString(), size: 220, backgroundColor: Colors.white),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(problem, key: const ValueKey('problem'), style: TextStyle(color: theme.colorScheme.error)),
                  ),
          ),
        ],
      ),
    );
  }
}
