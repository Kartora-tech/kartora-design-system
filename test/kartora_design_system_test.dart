import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kartora_design_system/kartora_design_system.dart';

void main() {
  test('formats currency and asset paths cleanly', () {
    expect(formatCurrency(320), 'Rs. 320');
    expect(assetPathForKey('avocado'), 'assets/images/avocado.jpg');
    expect(assetPathForKey(''), 'assets/images/avocado.jpg');
  });

  test('KartoraApiClient handles auth, cart, and 401 exceptions cleanly', () async {
    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/cart/items')) {
        expect(request.headers['Authorization'], 'Bearer jwt-123');
        return http.Response(
          jsonEncode({
            'items': [
              {'productId': 'avocado', 'quantity': 2},
            ],
            'subtotal': 640,
            'deliveryFee': 100,
            'total': 740,
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/account/profile')) {
        return http.Response(jsonEncode({'message': 'Unauthorized'}), 401);
      }
      return http.Response('{}', 404);
    });

    final client = KartoraApiClient(baseUrl: 'http://localhost:8080/api/v1', client: mockHttp);
    final cart = await client.adjustCart('jwt-123', 'avocado', 2);
    expect(cart.subtotal, 640);
    expect(cart.items.single.productId, 'avocado');

    await expectLater(
      client.fetchProfile('expired-token'),
      throwsA(predicate<KartoraApiException>((e) => e.isUnauthorized && e.statusCode == 401)),
    );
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
