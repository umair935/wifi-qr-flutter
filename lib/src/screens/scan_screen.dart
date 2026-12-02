import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/network_store.dart';
import '../wifi_config.dart';
import 'qr_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required this.store});

  final NetworkStore store;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  bool _busy = false;
  String? _lastRejected;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final config = WifiConfig.tryParse(raw);
      if (config == null) {
        if (!mounted) return;
        if (_lastRejected != raw) {
          _lastRejected = raw;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('That QR code is not a Wi-Fi code.')),
          );
        }
        continue;
      }
      _busy = true;
      await _controller.stop();
      if (!mounted) return;
      final save = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (context) => _FoundSheet(config: config),
      );
      if (!mounted) return;
      if (save == true) {
        await widget.store.save(config);
        if (!mounted) return;
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (context) => QrScreen(store: widget.store, config: config)),
        );
        return;
      }
      _busy = false;
      await _controller.start();
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Wi-Fi QR')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(24)),
              child: const Text('Point the camera at a Wi-Fi QR code', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoundSheet extends StatelessWidget {
  const _FoundSheet({required this.config});

  final WifiConfig config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(config.ssid, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(config.hidden ? '${config.security.label}, hidden network' : config.security.label),
          if (config.security != WifiSecurity.none) ...[
            const SizedBox(height: 12),
            SelectableText('Password: ${config.password}'),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Save network')),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Scan again')),
        ],
      ),
    );
  }
}
