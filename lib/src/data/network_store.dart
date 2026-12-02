import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../wifi_config.dart';

/// Saved networks, newest first. Passwords stay on the device.
class NetworkStore extends ChangeNotifier {
  NetworkStore({SharedPreferencesAsync? prefs}) : _prefs = prefs;

  static const _key = 'networks.v1';
  final SharedPreferencesAsync? _prefs;
  final List<WifiConfig> _networks = [];

  List<WifiConfig> get networks => List.unmodifiable(_networks);

  Future<void> load() async {
    final raw = await _prefs?.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _networks
        ..clear()
        ..addAll(list.map((e) => WifiConfig.fromJson(e as Map<String, dynamic>)));
    } on FormatException {
      _networks.clear();
    }
    notifyListeners();
  }

  /// Adds the network, replacing an existing entry with the same name.
  Future<void> save(WifiConfig config) async {
    _networks
      ..removeWhere((n) => n.ssid == config.ssid)
      ..insert(0, config);
    await _commit();
  }

  Future<void> remove(WifiConfig config) async {
    _networks.remove(config);
    await _commit();
  }

  Future<void> _commit() async {
    notifyListeners();
    await _prefs?.setString(_key, jsonEncode(_networks.map((n) => n.toJson()).toList()));
  }
}
