import 'package:material_ui/material_ui.dart';

import '../data/network_store.dart';
import '../wifi_config.dart';
import 'editor_screen.dart';
import 'qr_screen.dart';
import 'scan_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final NetworkStore store;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final networks = store.networks;
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Wi-Fi QR'),
            actions: [
              IconButton(
                tooltip: 'Scan a Wi-Fi QR code',
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () => _open(context, ScanScreen(store: store)),
              ),
            ],
          ),
          body: networks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi, size: 56, color: theme.colorScheme.primary),
                        const SizedBox(height: 16),
                        Text('No saved networks', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        const Text(
                          'Create a QR code for your Wi-Fi so guests can join by pointing their camera at it, '
                          'or scan one to save it here.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: networks.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final n = networks[index];
                    return ListTile(
                      leading: Icon(n.security == WifiSecurity.none ? Icons.wifi : Icons.wifi_password),
                      title: Text(n.ssid),
                      subtitle: Text(n.hidden ? '${n.security.label}, hidden network' : n.security.label),
                      trailing: const Icon(Icons.qr_code_2),
                      onTap: () => _open(context, QrScreen(store: store, config: n)),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _open(context, EditorScreen(store: store)),
            icon: const Icon(Icons.add),
            label: const Text('New QR code'),
          ),
        );
      },
    );
  }
}
