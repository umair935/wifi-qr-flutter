import 'package:material_ui/material_ui.dart';

import 'data/network_store.dart';
import 'screens/home_screen.dart';

class WifiQrApp extends StatelessWidget {
  const WifiQrApp({super.key, required this.store});

  final NetworkStore store;

  static const _seed = Color(0xFF3355D6);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wi-Fi QR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _seed), useMaterial3: true),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: HomeScreen(store: store),
    );
  }
}
