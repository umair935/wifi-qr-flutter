import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/data/network_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = NetworkStore(prefs: SharedPreferencesAsync());
  await store.load();
  runApp(WifiQrApp(store: store));
}
