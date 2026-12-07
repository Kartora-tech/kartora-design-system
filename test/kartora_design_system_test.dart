import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kartora_design_system/kartora_design_system.dart';

void main() {
  test('formats currency and asset paths cleanly', () {
    expect(formatCurrency(320), 'Rs. 320');
    expect(assetPathForKey('avocado'), 'assets/images/avocado.jpg');
    expect(assetPathForKey(''), 'assets/images/avocado.jpg');
  });

  test('KartoraApiClient reports unconfigured when baseUrl is empty', () {
    final client = KartoraApiClient(baseUrl: '');
    expect(client.isConfigured, isFalse);
  });

  testWidgets('KartoraCard and StatusTag render with semantic tokens', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildKartoraTheme(),
        home: const Scaffold(
          body: KartoraCard(
            child: StatusTag(label: 'ORGANIC', tone: TagTone.brand),
          ),
        ),
      ),
    );
    expect(find.text('ORGANIC'), findsOneWidget);
  });
}
