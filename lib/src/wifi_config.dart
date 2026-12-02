/// The Wi-Fi network QR format understood by Android and iOS cameras:
/// `WIFI:T:WPA;S:<ssid>;P:<password>;H:true;;`
/// Special characters (backslash, semicolon, comma, colon, double quote)
/// in the SSID and password are escaped with a backslash.
library;

enum WifiSecurity {
  wpa('WPA/WPA2/WPA3', 'WPA'),
  wep('WEP', 'WEP'),
  none('No password', 'nopass');

  const WifiSecurity(this.label, this.code);

  final String label;
  final String code;

  static WifiSecurity fromCode(String? code) {
    switch ((code ?? '').toUpperCase()) {
      case '':
      case 'NOPASS':
        return WifiSecurity.none;
      case 'WEP':
        return WifiSecurity.wep;
      default:
        // WPA, WPA2, WPA3, SAE and WPA2-EAP style codes all mean "has a password"
        return WifiSecurity.wpa;
    }
  }
}

class WifiConfig {
  const WifiConfig({
    required this.ssid,
    this.password = '',
    this.security = WifiSecurity.wpa,
    this.hidden = false,
  });

  final String ssid;
  final String password;
  final WifiSecurity security;
  final bool hidden;

  /// Returns a message describing the first problem, or null if the config is valid.
  String? validate() {
    if (ssid.isEmpty) return 'Enter the network name.';
    if (ssid.length > 32) return 'Network names are at most 32 characters.';
    if (security == WifiSecurity.wpa && (password.length < 8 || password.length > 63)) {
      return 'WPA passwords are 8 to 63 characters.';
    }
    if (security == WifiSecurity.wep && ![5, 13, 10, 26].contains(password.length)) {
      return 'WEP keys are 5 or 13 characters, or 10 or 26 hex digits.';
    }
    return null;
  }

  String toQrString() {
    final buffer = StringBuffer('WIFI:T:${security.code};S:${_escape(ssid)};');
    if (security != WifiSecurity.none) buffer.write('P:${_escape(password)};');
    if (hidden) buffer.write('H:true;');
    buffer.write(';');
    return buffer.toString();
  }

  /// Parses a scanned code. Returns null if it is not a Wi-Fi QR code.
  static WifiConfig? tryParse(String raw) {
    final text = raw.trim();
    if (!text.toUpperCase().startsWith('WIFI:')) return null;
    final fields = <String, String>{};
    final body = text.substring(5);
    var key = StringBuffer();
    var value = StringBuffer();
    var inValue = false;
    var escaped = false;
    var inQuotes = false;
    for (final ch in body.split('')) {
      if (escaped) {
        (inValue ? value : key).write(ch);
        escaped = false;
      } else if (ch == r'\') {
        escaped = true;
      } else if (!inValue && ch == ':') {
        inValue = true;
      } else if (ch == ';' && !inQuotes) {
        if (key.isNotEmpty) fields[key.toString().toUpperCase()] = value.toString();
        key = StringBuffer();
        value = StringBuffer();
        inValue = false;
      } else if (inValue && ch == '"') {
        value.write(_quote); // remember that this quote was not escaped
        inQuotes = !inQuotes;
      } else {
        (inValue ? value : key).write(ch);
      }
    }
    if (key.isNotEmpty && inValue) fields[key.toString().toUpperCase()] = value.toString();
    final ssid = fields['S'];
    if (ssid == null || ssid.isEmpty) return null;
    final security = WifiSecurity.fromCode(fields['T']);
    return WifiConfig(
      ssid: _unquote(ssid),
      password: security == WifiSecurity.none ? '' : _unquote(fields['P'] ?? ''),
      security: security,
      hidden: (fields['H'] ?? '').toLowerCase() == 'true',
    );
  }

  WifiConfig copyWith({String? ssid, String? password, WifiSecurity? security, bool? hidden}) => WifiConfig(
        ssid: ssid ?? this.ssid,
        password: password ?? this.password,
        security: security ?? this.security,
        hidden: hidden ?? this.hidden,
      );

  Map<String, dynamic> toJson() => {
        'ssid': ssid,
        'password': password,
        'security': security.name,
        'hidden': hidden,
      };

  factory WifiConfig.fromJson(Map<String, dynamic> json) => WifiConfig(
        ssid: json['ssid'] as String,
        password: json['password'] as String? ?? '',
        security: WifiSecurity.values.asNameMap()[json['security']] ?? WifiSecurity.wpa,
        hidden: json['hidden'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is WifiConfig &&
      other.ssid == ssid &&
      other.password == password &&
      other.security == security &&
      other.hidden == hidden;

  @override
  int get hashCode => Object.hash(ssid, password, security, hidden);
}

String _escape(String s) => s.replaceAllMapped(RegExp(r'[\\;,:"]'), (m) => '\\${m[0]}');

/// Marks an unescaped double quote while parsing.
const _quote = '\u0000';

/// Some generators wrap values in unescaped double quotes; strip that pair.
/// Escaped quotes are part of the value and are kept.
String _unquote(String s) {
  final wrapped = s.length >= 2 && s.startsWith(_quote) && s.endsWith(_quote);
  final inner = wrapped ? s.substring(1, s.length - 1) : s;
  return inner.replaceAll(_quote, '"');
}
