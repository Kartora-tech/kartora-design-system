import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kartora_models.dart';

class KartoraApiException implements Exception {
  const KartoraApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'KartoraApiException($statusCode): $message';
}

class KartoraApiClient {
  KartoraApiClient({String? baseUrl, http.Client? client})
    : _baseUrl = (baseUrl ?? const String.fromEnvironment('KARTORA_API_URL'))
          .replaceAll(RegExp(r'/+$'), ''),
      _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  bool get isConfigured => _baseUrl.isNotEmpty;
  String get baseUrl => _baseUrl;

  Future<AuthSession> login({required String email, required String password}) async {
    final data = await _request('POST', '/auth/login', body: {'email': email, 'password': password});
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }

  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? city,
  }) async {
    final data = await _request(
      'POST',
      '/auth/register',
      body: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'city': city ?? 'Kathmandu',
      },
    );
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }

  Future<AuthSession> demoLogin(UserRole role) async {
    final data = await _request('POST', '/auth/demo-login', body: {'role': role.apiName});
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Product>> fetchPublicProducts() async {
    final list = await _request('GET', '/catalog/products') as List<dynamic>;
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<HeroSlide>> fetchPublishedSlides() async {
    final list = await _request('GET', '/cms/slides') as List<dynamic>;
    return list.map((e) => HeroSlide.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Order>> fetchMyOrders(String token) async {
    final list = await _request('GET', '/orders/my', token: token) as List<dynamic>;
    return list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Order> placeOrder(
    String token, {
    required String customerName,
    required String phone,
    required String streetAddress,
    required String city,
    required String deliverySlot,
    required String paymentMethod,
    required List<CartLine> items,
    String? deliveryNote,
  }) async {
    final data = await _request(
      'POST',
      '/orders',
      token: token,
      body: {
        'customerName': customerName,
        'phone': phone,
        'streetAddress': streetAddress,
        'city': city,
        'deliverySlot': deliverySlot,
        'deliveryNote': deliveryNote,
        'paymentMethod': paymentMethod,
        'items': items.map((i) => {'productId': i.productId, 'quantity': i.quantity}).toList(),
      },
    );
    return Order.fromJson(data as Map<String, dynamic>);
  }

  Future<dynamic> _request(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    if (!isConfigured) {
      throw StateError('KARTORA_API_URL is not configured.');
    }
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    final encoded = body == null ? null : jsonEncode(body);
    final http.Response response;
    switch (method) {
      case 'GET':
        response = await _client.get(uri, headers: headers);
      case 'POST':
        response = await _client.post(uri, headers: headers, body: encoded);
      case 'PUT':
        response = await _client.put(uri, headers: headers, body: encoded);
      case 'PATCH':
        response = await _client.patch(uri, headers: headers, body: encoded);
      case 'DELETE':
        response = await _client.delete(uri, headers: headers);
      default:
        throw ArgumentError('Unsupported HTTP method: $method');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = response.body;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] is String) {
          message = decoded['message'] as String;
        }
      } catch (_) {}
      throw KartoraApiException(response.statusCode, message);
    }
    if (response.statusCode == 204 || response.body.isEmpty) {
      return null;
    }
    return jsonDecode(response.body);
  }
}
