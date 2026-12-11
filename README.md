# Wi-Fi QR

A Flutter app for sharing Wi-Fi without spelling out the password. Create a QR code for your network and guests join by pointing their phone camera at it, or scan someone else's code to save the network.

**Live demo:** [umair935.github.io/wifi-qr-flutter/](https://umair935.github.io/wifi-qr-flutter/)

[![Flutter CI](https://github.com/umair935/wifi-qr-flutter/actions/workflows/flutter.yml/badge.svg)](https://github.com/umair935/wifi-qr-flutter/actions/workflows/flutter.yml)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?style=flat&logo=dart&logoColor=white)

<p align="center"><img src="docs/images/poster.jpg" alt="Wi-Fi QR overview" width="460"></p>

## Screenshots

<p>
  <img src="docs/images/01-every-saved-network-in-one-list.jpg" alt="Every saved network in one list" width="49%">
  <img src="docs/images/02-the-code-updates-as-you-type.jpg" alt="The code updates as you type" width="49%">
  <img src="docs/images/03-checks-before-a-bad-code-is-made.jpg" alt="Checks before a bad code is made" width="49%">
  <img src="docs/images/04-show-the-code-to-a-guest.jpg" alt="Show the code to a guest" width="49%">
  <img src="docs/images/05-special-characters-handled.jpg" alt="Special characters handled" width="49%">
</p>

## Features

- Generate a Wi-Fi QR code for WPA/WPA2/WPA3, WEP or open networks, including hidden networks
- Live preview while typing, with checks for name length and password rules
- Scan a Wi-Fi QR code with the camera and save the network
- Saved networks list; open one to show its code full size for a guest, reveal or copy the password, edit or delete it
- Everything stays on the phone; nothing is uploaded
- Light and dark theme

## The QR format

Phones understand codes of the form

```
WIFI:T:WPA;S:Flat 4B;P:chai-and-biscuits;H:true;;
```

where `T` is the security type, `S` the network name, `P` the password and `H` marks a hidden network. Backslash, semicolon, comma, colon and double quote inside the name or password must be escaped with a backslash, so a network called `Lab;5G` becomes `S:Lab\;5G;`.

`lib/src/wifi_config.dart` writes and reads this format without any package. The parser also accepts fields in any order, lowercase keys, `WPA2`/`WPA3`/`SAE` type codes and values wrapped in quotes by other generators. The tests include 2,000 random networks with every special character that must survive a write and read unchanged.

## Project structure

```
lib/
  main.dart
  src/
    wifi_config.dart            QR format: encode, parse, validate
    data/network_store.dart     saved networks (shared_preferences)
    screens/home_screen.dart    saved networks
    screens/editor_screen.dart  create or edit a network with live preview
    screens/qr_screen.dart      full-size code, password, copy, edit, delete
    screens/scan_screen.dart    camera scanner (mobile_scanner)
test/
  wifi_config_test.dart  widget_test.dart
```

Packages: [`qr_flutter`](https://pub.dev/packages/qr_flutter) draws the code, [`mobile_scanner`](https://pub.dev/packages/mobile_scanner) reads it, [`shared_preferences`](https://pub.dev/packages/shared_preferences) stores the list, and Material widgets come from [`material_ui`](https://pub.dev/packages/material_ui).

## Getting started

Requires Flutter 3.47 or newer.

```bash
git clone https://github.com/umair935/wifi-qr-flutter.git
cd wifi-qr-flutter
flutter create . --platforms=android,ios,web   # generates the platform folders
flutter pub get
flutter run
```

On iOS, add `NSCameraUsageDescription` to `ios/Runner/Info.plist` before scanning. Android needs no extra setup.

## Tests

```bash
flutter test
```

GitHub Actions runs `flutter analyze` and `flutter test`, then builds the web app and a release APK as workflow artifacts.

## Author

**Umair Aslam** · [GitHub](https://github.com/umair935) · [Portfolio](https://umair935-portfolio.vercel.app)
