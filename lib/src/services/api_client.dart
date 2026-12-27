import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kartora_models.dart';

class KartoraApiException implements Exception {
  const KartoraApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  bool get isUnauthorized => statusCode == 401;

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

  // Catalog, Reviews & Q&A
  Future<List<Product>> fetchPublicProducts() async {
    final list = await _request('GET', '/catalog/products') as List<dynamic>;
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> fetchManageProducts(String token) async {
    final list = await _request('GET', '/catalog/manage/products', token: token) as List<dynamic>;
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> fetchProduct(String productId) async {
    final data = await _request('GET', '/catalog/products/$productId');
    return Product.fromJson(data as Map<String, dynamic>);
  }

  Future<Product> createProduct(
    String token, {
    required String name,
    required String category,
    required int price,
    required int originalPrice,
    required String unit,
    required int stock,
    required String description,
    String? imageKey,
  }) async {
    final data = await _request(
      'POST',
      '/catalog/products',
      token: token,
      body: {
        'name': name,
        'category': category,
        'price': price,
        'originalPrice': originalPrice,
        'unit': unit,
        'stock': stock,
        'description': description,
        'imageKey': imageKey,
      },
    );
    return Product.fromJson(data as Map<String, dynamic>);
  }

  Future<Product> updateProductStatus(String token, String productId, String status) async {
    final data = await _request(
      'PATCH',
      '/catalog/products/$productId/status',
      token: token,
      body: {'status': status},
    );
    return Product.fromJson(data as Map<String, dynamic>);
  }

  Future<Product> updateProductStock(String token, String productId, int stock) async {
    final data = await _request(
      'PATCH',
      '/catalog/products/$productId/stock',
      token: token,
      body: {'stock': stock},
    );
    return Product.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteProduct(String token, String productId) async {
    await _request('DELETE', '/catalog/products/$productId', token: token);
  }

  Future<List<ProductReview>> fetchReviews(String productId) async {
    final list = await _request('GET', '/catalog/products/$productId/reviews') as List<dynamic>;
    return list.map((e) => ProductReview.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ProductReview> createReview(
    String token,
    String productId, {
    required int rating,
    required String title,
    required String comment,
  }) async {
    final data = await _request(
      'POST',
      '/catalog/products/$productId/reviews',
      token: token,
      body: {'rating': rating, 'title': title, 'comment': comment},
    );
    return ProductReview.fromJson(data as Map<String, dynamic>);
  }

  Future<List<ProductQuestion>> fetchQuestions(String productId) async {
    final list = await _request('GET', '/catalog/products/$productId/questions') as List<dynamic>;
    return list.map((e) => ProductQuestion.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ProductQuestion> createQuestion(String token, String productId, String question) async {
    final data = await _request(
      'POST',
      '/catalog/products/$productId/questions',
      token: token,
      body: {'question': question},
    );
    return ProductQuestion.fromJson(data as Map<String, dynamic>);
  }

  Future<ProductQuestion> answerQuestion(String token, String questionId, String answer) async {
    final data = await _request(
      'PATCH',
      '/catalog/questions/$questionId/answer',
      token: token,
      body: {'answer': answer},
    );
    return ProductQuestion.fromJson(data as Map<String, dynamic>);
  }

  // Cart & Favorites
  Future<CartState> fetchCart(String token) async {
    final data = await _request('GET', '/cart', token: token);
    return CartState.fromJson(data as Map<String, dynamic>);
  }

  Future<CartState> adjustCart(String token, String productId, int delta) async {
    final data = await _request(
      'POST',
      '/cart/items',
      token: token,
      body: {'productId': productId, 'delta': delta},
    );
    return CartState.fromJson(data as Map<String, dynamic>);
  }

  Future<void> clearCart(String token) async {
    await _request('DELETE', '/cart', token: token);
  }

  Future<List<String>> fetchFavorites(String token) async {
    final list = await _request('GET', '/favorites', token: token) as List<dynamic>;
    return list.cast<String>();
  }

  Future<List<String>> toggleFavorite(String token, String productId) async {
    final list = await _request('POST', '/favorites/$productId', token: token) as List<dynamic>;
    return list.cast<String>();
  }

  // Orders
  Future<List<Order>> fetchMyOrders(String token) async {
    final list = await _request('GET', '/orders/my', token: token) as List<dynamic>;
    return list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Order>> fetchAllOrders(String token) async {
    final list = await _request('GET', '/orders', token: token) as List<dynamic>;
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
    double? deliveryLat,
    double? deliveryLng,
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
        'deliveryLat': ?deliveryLat,
        'deliveryLng': ?deliveryLng,
        'items': items.map((i) => {'productId': i.productId, 'quantity': i.quantity}).toList(),
      },
    );
    return Order.fromJson(data as Map<String, dynamic>);
  }

  Future<Order> fetchOrderById(String token, String orderId) async {
    final data = await _request('GET', '/orders/$orderId', token: token);
    return Order.fromJson(data as Map<String, dynamic>);
  }

  Future<Order> updateOrderStatus(String token, String orderId, String status) async {
    final data = await _request(
      'PATCH',
      '/orders/$orderId/status',
      token: token,
      body: {'status': status},
    );
    return Order.fromJson(data as Map<String, dynamic>);
  }

  Future<Order> updateOrderLocation(
    String token,
    String orderId, {
    required double latitude,
    required double longitude,
  }) async {
    final data = await _request(
      'PATCH',
      '/orders/$orderId/location',
      token: token,
      body: {'latitude': latitude, 'longitude': longitude},
    );
    return Order.fromJson(data as Map<String, dynamic>);
  }

  // Account, Support & Newsletter
  Future<UserProfile> fetchProfile(String token) async {
    final data = await _request('GET', '/account/profile', token: token);
    return UserProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<UserProfile> updateProfile(
    String token, {
    required String fullName,
    required String email,
    required String phone,
    required String city,
  }) async {
    final data = await _request(
      'PUT',
      '/account/profile',
      token: token,
      body: {'fullName': fullName, 'email': email, 'phone': phone, 'city': city},
    );
    return UserProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<UserProfile> updatePreferences(
    String token, {
    required bool emailNotif,
    required bool smsNotif,
    required bool offerNotif,
  }) async {
    final data = await _request(
      'PATCH',
      '/account/preferences',
      token: token,
      body: {'emailNotif': emailNotif, 'smsNotif': smsNotif, 'offerNotif': offerNotif},
    );
    return UserProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<List<SavedAddress>> fetchAddresses(String token) async {
    final list = await _request('GET', '/account/addresses', token: token) as List<dynamic>;
    return list.map((e) => SavedAddress.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SavedAddress> addAddress(
    String token, {
    required String label,
    required String name,
    required String phone,
    required String street,
    required String district,
  }) async {
    final data = await _request(
      'POST',
      '/account/addresses',
      token: token,
      body: {
        'label': label,
        'name': name,
        'phone': phone,
        'street': street,
        'district': district,
      },
    );
    return SavedAddress.fromJson(data as Map<String, dynamic>);
  }

  Future<List<SavedAddress>> setDefaultAddress(String token, int addressId) async {
    final list = await _request('PATCH', '/account/addresses/$addressId/default', token: token) as List<dynamic>;
    return list.map((e) => SavedAddress.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> deleteAddress(String token, int addressId) async {
    await _request('DELETE', '/account/addresses/$addressId', token: token);
  }

  Future<List<NotificationItem>> fetchNotifications(String token) async {
    final list = await _request('GET', '/notifications', token: token) as List<dynamic>;
    return list.map((e) => NotificationItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> markNotificationRead(String token, int notificationId) async {
    await _request('PATCH', '/notifications/$notificationId/read', token: token);
  }

  Future<void> markAllNotificationsRead(String token) async {
    await _request('PATCH', '/notifications/read-all', token: token);
  }

  Future<void> deleteNotification(String token, int notificationId) async {
    await _request('DELETE', '/notifications/$notificationId', token: token);
  }

  Future<List<SupportTicket>> fetchTickets(String token) async {
    final list = await _request('GET', '/support/tickets', token: token) as List<dynamic>;
    return list.map((e) => SupportTicket.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SupportTicket> createTicket(
    String token, {
    required String subject,
    String? relatedOrderId,
    required String message,
  }) async {
    final data = await _request(
      'POST',
      '/support/tickets',
      token: token,
      body: {
        'subject': subject,
        'relatedOrderId': relatedOrderId,
        'message': message,
      },
    );
    return SupportTicket.fromJson(data as Map<String, dynamic>);
  }

  Future<List<ChatMessage>> fetchChat(String token) async {
    final list = await _request('GET', '/support/chat', token: token) as List<dynamic>;
    return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ChatMessage>> sendChat(String token, String text) async {
    final list = await _request('POST', '/support/chat', token: token, body: {'text': text});
    return (list as List<dynamic>).map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> subscribeNewsletter(String email) async {
    await _request('POST', '/newsletter/subscribe', body: {'email': email});
  }

  // CMS & Management & Delivery
  Future<List<HeroSlide>> fetchPublishedSlides() async {
    final list = await _request('GET', '/cms/slides') as List<dynamic>;
    return list.map((e) => HeroSlide.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<HeroSlide>> fetchAllSlides(String token) async {
    final list = await _request('GET', '/cms/admin/slides', token: token) as List<dynamic>;
    return list.map((e) => HeroSlide.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<HeroSlide> toggleSlideStatus(String token, String slideId) async {
    final data = await _request('PATCH', '/cms/slides/$slideId/toggle', token: token);
    return HeroSlide.fromJson(data as Map<String, dynamic>);
  }

  Future<List<HeroSlide>> moveSlide(String token, String slideId, int direction) async {
    final list = await _request('PATCH', '/cms/slides/$slideId/move?direction=$direction', token: token) as List<dynamic>;
    return list.map((e) => HeroSlide.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> deleteSlide(String token, String slideId) async {
    await _request('DELETE', '/cms/slides/$slideId', token: token);
  }

  Future<CmsPage> fetchPublishedPage(String slug) async {
    final data = await _request('GET', '/cms/pages/$slug');
    return CmsPage.fromJson(data as Map<String, dynamic>);
  }

  Future<List<CmsPage>> fetchAllPages(String token) async {
    final list = await _request('GET', '/cms/admin/pages', token: token) as List<dynamic>;
    return list.map((e) => CmsPage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CmsPage> togglePageStatus(String token, String pageId) async {
    final data = await _request('PATCH', '/cms/pages/$pageId/toggle', token: token);
    return CmsPage.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletePage(String token, String pageId) async {
    await _request('DELETE', '/cms/pages/$pageId', token: token);
  }

  Future<List<ManagementRecord>> fetchManagementSection(String token, String section) async {
    final list = await _request('GET', '/management/$section', token: token) as List<dynamic>;
    return list.map((e) => ManagementRecord.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ManagementRecord> createManagementRecord(
    String token,
    String section, {
    required String name,
    required String detail,
    required String value,
    String status = 'Active',
  }) async {
    final data = await _request(
      'POST',
      '/management/$section',
      token: token,
      body: {'name': name, 'detail': detail, 'value': value, 'status': status},
    );
    return ManagementRecord.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteManagementRecord(String token, String section, String recordId) async {
    await _request('DELETE', '/management/$section/$recordId', token: token);
  }

  Future<DeliveryPartnerProfile> fetchDeliveryProfile(String token) async {
    final data = await _request('GET', '/delivery/profile', token: token);
    return DeliveryPartnerProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<DeliveryPartnerProfile> updateDeliveryProfile(
    String token, {
    required String name,
    required String phone,
    required String vehicle,
    required String zone,
  }) async {
    final data = await _request(
      'PUT',
      '/delivery/profile',
      token: token,
      body: {'name': name, 'phone': phone, 'vehicle': vehicle, 'zone': zone},
    );
    return DeliveryPartnerProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<DeliveryPartnerProfile> toggleDeliveryOnline(String token, bool online) async {
    final data = await _request(
      'PATCH',
      '/delivery/profile/online',
      token: token,
      body: {'online': online},
    );
    return DeliveryPartnerProfile.fromJson(data as Map<String, dynamic>);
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
