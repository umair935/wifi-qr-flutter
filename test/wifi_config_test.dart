import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wifi_qr/src/wifi_config.dart';

void main() {
  group('toQrString', () {
    test('WPA network', () {
      const c = WifiConfig(ssid: 'Home', password: 'secret123');
      expect(c.toQrString(), 'WIFI:T:WPA;S:Home;P:secret123;;');
    });

    test('open hidden network has no password field', () {
      const c = WifiConfig(ssid: 'Cafe', security: WifiSecurity.none, hidden: true);
      expect(c.toQrString(), 'WIFI:T:nopass;S:Cafe;H:true;;');
    });

    test('special characters are escaped', () {
      const c = WifiConfig(ssid: 'Lab;5G', password: r'a\b:c,d"e');
      expect(c.toQrString(), r'WIFI:T:WPA;S:Lab\;5G;P:a\\b\:c\,d\"e;;');
    });
  });

  group('tryParse', () {
    test('fields in any order and case', () {
      final c = WifiConfig.tryParse(r'wifi:p:x\:y;t:SAE;s:Lab\;5G;h:TRUE;;')!;
      expect(c, const WifiConfig(ssid: 'Lab;5G', password: 'x:y', hidden: true));
    });

    test('quoted values from other generators', () {
      final c = WifiConfig.tryParse('WIFI:S:"Home Net";T:WPA2;P:"pa;ss";;')!;
      expect(c.ssid, 'Home Net');
      expect(c.password, 'pa;ss');
    });

    test('escaped quotes stay in the password', () {
      const original = WifiConfig(ssid: 'Q', password: '"quoted"');
      expect(WifiConfig.tryParse(original.toQrString()), original);
    });

    test('open network ignores any password', () {
      final c = WifiConfig.tryParse('WIFI:T:nopass;S:Cafe;P:ignored;;')!;
      expect(c.security, WifiSecurity.none);
      expect(c.password, '');
    });

    test('rejects other codes', () {
      expect(WifiConfig.tryParse('https://example.com'), isNull);
      expect(WifiConfig.tryParse('WIFI:T:WPA;P:abc;;'), isNull);
    });

    test('random networks survive a round trip', () {
      final rng = Random(7);
      const alphabet = r'abcXYZ019 _-@#é\;,:"';
      String word(int min, int max) =>
          String.fromCharCodes(List.generate(min + rng.nextInt(max - min + 1), (_) => alphabet.codeUnitAt(rng.nextInt(alphabet.length))));
      for (var i = 0; i < 2000; i++) {
        final security = WifiSecurity.values[rng.nextInt(3)];
        final c = WifiConfig(
          ssid: word(1, 20),
          password: security == WifiSecurity.none ? '' : word(8, 30),
          security: security,
          hidden: rng.nextBool(),
        );
        expect(WifiConfig.tryParse(c.toQrString()), c, reason: c.toQrString());
      }
    });
  });

  group('validate', () {
    test('rules', () {
      expect(const WifiConfig(ssid: '').validate(), isNotNull);
      expect(const WifiConfig(ssid: 'a', password: 'short').validate(), contains('8 to 63'));
      expect(const WifiConfig(ssid: 'a', password: '12345678').validate(), isNull);
      expect(const WifiConfig(ssid: 'a', password: 'abcde', security: WifiSecurity.wep).validate(), isNull);
      expect(const WifiConfig(ssid: 'a', security: WifiSecurity.none).validate(), isNull);
      expect(WifiConfig(ssid: 'x' * 33, security: WifiSecurity.none).validate(), isNotNull);
    });
  });

  test('JSON round trip', () {
    const c = WifiConfig(ssid: 'Home', password: 'secret123', hidden: true);
    expect(WifiConfig.fromJson(c.toJson()), c);
  });
}
