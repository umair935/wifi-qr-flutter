import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wifi_qr/src/app.dart';
import 'package:wifi_qr/src/data/network_store.dart';

void main() {
  testWidgets('create a QR code, save it and see it in the list', (tester) async {
    final store = NetworkStore();
    await tester.pumpWidget(WifiQrApp(store: store));
    expect(find.text('No saved networks'), findsOneWidget);

    await tester.tap(find.text('New QR code'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Network name (SSID)'), 'Flat 4B');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'short');
    await tester.pump();
    expect(find.byKey(const ValueKey('problem')), findsOneWidget);
    expect(find.byType(QrImageView), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'chai-and-biscuits');
    await tester.pump();
    expect(find.byType(QrImageView), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('point it at this code to join Flat 4B'), findsOneWidget);
    expect(store.networks.single.ssid, 'Flat 4B');

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.text('chai-and-biscuits'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Flat 4B'), findsOneWidget);
  });
}
