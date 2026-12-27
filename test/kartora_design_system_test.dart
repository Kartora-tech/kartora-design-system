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

  test('computes haversine distance and updates live order location via API', () async {
    final km = kartoraDistanceKm(const OsmCoord(27.7172, 85.3240), const OsmCoord(27.7007, 85.3001));
    expect(km, greaterThan(2.0));
    expect(km, lessThan(4.0));

    final mockHttp = MockClient((request) async {
      if (request.method == 'PATCH' && request.url.path.endsWith('/orders/KT-900/location')) {
        return http.Response(
          jsonEncode({
            'id': 'KT-900',
            'dateLabel': 'Dec 27, 2026',
            'subtotal': 320,
            'deliveryFee': 100,
            'total': 420,
            'status': 'In transit',
            'milestoneStep': 2,
            'customerName': 'Sita Karki',
            'phone': '9841234567',
            'deliveryAddress': 'Lazimpat, Kathmandu',
            'deliveryCity': 'Kathmandu',
            'deliverySlot': 'Today 4-6 PM',
            'paymentMethod': 'Cash on delivery',
            'pickupLat': 27.7172,
            'pickupLng': 85.3240,
            'deliveryLat': 27.7007,
            'deliveryLng': 85.3001,
            'riderLat': 27.7100,
            'riderLng': 85.3120,
            'locationUpdatedAt': '22:15:00',
            'items': <Map<String, dynamic>>[],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final client = KartoraApiClient(baseUrl: 'http://localhost:8085/api/v1', client: mockHttp);
    final updated = await client.updateOrderLocation(
      'jwt-rider',
      'KT-900',
      latitude: 27.7100,
      longitude: 85.3120,
    );
    expect(updated.riderLat, 27.7100);
    expect(updated.riderLng, 85.3120);
    expect(updated.locationUpdatedAt, '22:15:00');
  });

  testWidgets('KartoraOsmMap renders hub, rider, drop markers and OSM attribution', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildKartoraTheme(),
        home: const Scaffold(
          body: KartoraOsmMap(
            pickup: OsmCoord(27.7172, 85.3240),
            rider: OsmCoord(27.7100, 85.3120),
            destination: OsmCoord(27.7007, 85.3001),
          ),
        ),
      ),
    );
    expect(find.text('Hub'), findsOneWidget);
    expect(find.text('Rider'), findsOneWidget);
    expect(find.text('Drop'), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });
}
