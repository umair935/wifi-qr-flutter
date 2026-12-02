import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/network_store.dart';
import '../wifi_config.dart';
import 'editor_screen.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key, required this.store, required this.config});

  final NetworkStore store;
  final WifiConfig config;

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  bool _showPassword = false;

  Future<void> _copy(String text, String what) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what copied')));
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${widget.config.ssid}?'),
        content: const Text('The saved network and its password will be removed from this phone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await widget.store.remove(widget.config);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.config;
    final hasPassword = c.security != WifiSecurity.none;
    return Scaffold(
      appBar: AppBar(
        title: Text(c.ssid),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (context) => EditorScreen(store: widget.store, initial: c)),
            ),
          ),
          IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: QrImageView(
                data: c.toQrString(),
                size: 260,
                backgroundColor: Colors.white,
                semanticsLabel: 'QR code to join ${c.ssid}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Ask your guest to open their camera and point it at this code to join ${c.ssid}.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.wifi),
            title: Text(c.ssid),
            subtitle: Text(c.hidden ? '${c.security.label}, hidden network' : c.security.label),
          ),
          if (hasPassword)
            ListTile(
              leading: const Icon(Icons.key_outlined),
              title: Text(_showPassword ? c.password : '•' * c.password.length, key: const ValueKey('password')),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: _showPassword ? 'Hide password' : 'Show password',
                    icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                  ),
                  IconButton(
                    tooltip: 'Copy password',
                    icon: const Icon(Icons.copy),
                    onPressed: () => _copy(c.password, 'Password'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
