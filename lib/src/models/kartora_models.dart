enum UserRole {
  customer('CUSTOMER', 'Customer'),
  seller('SELLER', 'Seller'),
  delivery('DELIVERY', 'Delivery'),
  admin('ADMIN', 'Admin');

  const UserRole(this.apiName, this.label);
  final String apiName;
  final String label;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (r) => r.apiName == value.toUpperCase() || r.name == value.toLowerCase(),
      orElse: () => UserRole.customer,
    );
  }
}

enum SortMode { featured, rating, priceAsc, priceDesc }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.city,
    required this.rewardPoints,
    required this.emailNotif,
    required this.smsNotif,
    required this.offerNotif,
    required this.passwordUpdatedLabel,
  });

  final int id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final String city;
  final int rewardPoints;
  final bool emailNotif;
  final bool smsNotif;
  final bool offerNotif;
  final String passwordUpdatedLabel;

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? city,
    int? rewardPoints,
    bool? emailNotif,
    bool? smsNotif,
    bool? offerNotif,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role,
      city: city ?? this.city,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      emailNotif: emailNotif ?? this.emailNotif,
      smsNotif: smsNotif ?? this.smsNotif,
      offerNotif: offerNotif ?? this.offerNotif,
      passwordUpdatedLabel: passwordUpdatedLabel,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'role': role.apiName,
    'city': city,
    'rewardPoints': rewardPoints,
    'emailNotif': emailNotif,
    'smsNotif': smsNotif,
    'offerNotif': offerNotif,
    'passwordUpdatedLabel': passwordUpdatedLabel,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as int,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    role: UserRole.fromString(json['role'] as String),
    city: json['city'] as String,
    rewardPoints: json['rewardPoints'] as int,
    emailNotif: json['emailNotif'] as bool,
    smsNotif: json['smsNotif'] as bool,
    offerNotif: json['offerNotif'] as bool,
    passwordUpdatedLabel: json['passwordUpdatedLabel'] as String,
  );
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.unit,
    required this.rating,
    required this.reviewsCount,
    required this.imageKey,
    this.badge,
    required this.stock,
    required this.status,
    required this.description,
    this.brand,
    this.origin,
    this.storage,
    this.shelfLife,
    this.returnPolicy,
    required this.highlights,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final int originalPrice;
  final String unit;
  final double rating;
  final int reviewsCount;
  final String imageKey;
  final String? badge;
  final int stock;
  final String status;
  final String description;
  final String? brand;
  final String? origin;
  final String? storage;
  final String? shelfLife;
  final String? returnPolicy;
  final List<String> highlights;

  Product copyWith({
    String? name,
    String? category,
    int? price,
    int? originalPrice,
    String? unit,
    double? rating,
    int? reviewsCount,
    String? imageKey,
    String? badge,
    int? stock,
    String? status,
    String? description,
    List<String>? highlights,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      unit: unit ?? this.unit,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      imageKey: imageKey ?? this.imageKey,
      badge: badge ?? this.badge,
      stock: stock ?? this.stock,
      status: status ?? this.status,
      description: description ?? this.description,
      brand: brand,
      origin: origin,
      storage: storage,
      shelfLife: shelfLife,
      returnPolicy: returnPolicy,
      highlights: highlights ?? this.highlights,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'price': price,
    'originalPrice': originalPrice,
    'unit': unit,
    'rating': rating,
    'reviewsCount': reviewsCount,
    'imageKey': imageKey,
    'badge': badge,
    'stock': stock,
    'status': status,
    'description': description,
    'brand': brand,
    'origin': origin,
    'storage': storage,
    'shelfLife': shelfLife,
    'returnPolicy': returnPolicy,
    'highlights': highlights,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    price: json['price'] as int,
    originalPrice: json['originalPrice'] as int,
    unit: json['unit'] as String,
    rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    reviewsCount: json['reviewsCount'] as int? ?? 0,
    imageKey: json['imageKey'] as String? ?? 'avocado',
    badge: json['badge'] as String?,
    stock: json['stock'] as int? ?? 0,
    status: json['status'] as String? ?? 'Approved',
    description: json['description'] as String? ?? '',
    brand: json['brand'] as String?,
    origin: json['origin'] as String?,
    storage: json['storage'] as String?,
    shelfLife: json['shelfLife'] as String?,
    returnPolicy: json['returnPolicy'] as String?,
    highlights: ((json['highlights'] as List<dynamic>?) ?? const []).cast<String>(),
  );
}

class ProductReview {
  const ProductReview({
    required this.id,
    required this.productId,
    required this.authorName,
    required this.rating,
    required this.title,
    required this.comment,
    required this.dateLabel,
    required this.verified,
  });

  final String id;
  final String productId;
  final String authorName;
  final int rating;
  final String title;
  final String comment;
  final String dateLabel;
  final bool verified;

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'authorName': authorName,
    'rating': rating,
    'title': title,
    'comment': comment,
    'dateLabel': dateLabel,
    'verified': verified,
  };

  factory ProductReview.fromJson(Map<String, dynamic> json) => ProductReview(
    id: json['id'] as String,
    productId: json['productId'] as String,
    authorName: json['authorName'] as String,
    rating: json['rating'] as int,
    title: json['title'] as String,
    comment: json['comment'] as String,
    dateLabel: json['dateLabel'] as String,
    verified: json['verified'] as bool,
  );
}

class ProductQuestion {
  const ProductQuestion({
    required this.id,
    required this.productId,
    required this.authorName,
    required this.question,
    required this.askedAtLabel,
    this.answer,
    this.answeredBy,
  });

  final String id;
  final String productId;
  final String authorName;
  final String question;
  final String askedAtLabel;
  final String? answer;
  final String? answeredBy;

  ProductQuestion copyWith({String? answer, String? answeredBy}) => ProductQuestion(
    id: id,
    productId: productId,
    authorName: authorName,
    question: question,
    askedAtLabel: askedAtLabel,
    answer: answer ?? this.answer,
    answeredBy: answeredBy ?? this.answeredBy,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'authorName': authorName,
    'question': question,
    'askedAtLabel': askedAtLabel,
    'answer': answer,
    'answeredBy': answeredBy,
  };

  factory ProductQuestion.fromJson(Map<String, dynamic> json) => ProductQuestion(
    id: json['id'] as String,
    productId: json['productId'] as String,
    authorName: json['authorName'] as String,
    question: json['question'] as String,
    askedAtLabel: json['askedAtLabel'] as String,
    answer: json['answer'] as String?,
    answeredBy: json['answeredBy'] as String?,
  );
}

class CartLine {
  const CartLine({required this.productId, required this.quantity});

  final String productId;
  final int quantity;

  CartLine copyWith({int? quantity}) => CartLine(
    productId: productId,
    quantity: quantity ?? this.quantity,
  );

  Map<String, dynamic> toJson() => {'productId': productId, 'quantity': quantity};

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
    productId: json['productId'] as String,
    quantity: json['quantity'] as int,
  );
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final String unit;
  final int unitPrice;
  final int quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'unit': unit,
    'unitPrice': unitPrice,
    'quantity': quantity,
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    unit: json['unit'] as String,
    unitPrice: json['unitPrice'] as int,
    quantity: json['quantity'] as int,
  );
}

class Order {
  const Order({
    required this.id,
    required this.dateLabel,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.milestoneStep,
    required this.customerName,
    required this.phone,
    required this.deliveryAddress,
    required this.deliveryCity,
    required this.deliverySlot,
    required this.paymentMethod,
    this.deliveryNote,
    this.pickupLat = 27.7172,
    this.pickupLng = 85.3240,
    this.deliveryLat,
    this.deliveryLng,
    this.riderLat,
    this.riderLng,
    this.locationUpdatedAt,
    required this.items,
  });

  final String id;
  final String dateLabel;
  final int subtotal;
  final int deliveryFee;
  final int total;
  final String status;
  final int milestoneStep;
  final String customerName;
  final String phone;
  final String deliveryAddress;
  final String deliveryCity;
  final String deliverySlot;
  final String paymentMethod;
  final String? deliveryNote;
  final double pickupLat;
  final double pickupLng;
  final double? deliveryLat;
  final double? deliveryLng;
  final double? riderLat;
  final double? riderLng;
  final String? locationUpdatedAt;
  final List<OrderItem> items;

  Order copyWith({
    String? status,
    int? milestoneStep,
    double? riderLat,
    double? riderLng,
    String? locationUpdatedAt,
  }) => Order(
    id: id,
    dateLabel: dateLabel,
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    total: total,
    status: status ?? this.status,
    milestoneStep: milestoneStep ?? this.milestoneStep,
    customerName: customerName,
    phone: phone,
    deliveryAddress: deliveryAddress,
    deliveryCity: deliveryCity,
    deliverySlot: deliverySlot,
    paymentMethod: paymentMethod,
    deliveryNote: deliveryNote,
    pickupLat: pickupLat,
    pickupLng: pickupLng,
    deliveryLat: deliveryLat,
    deliveryLng: deliveryLng,
    riderLat: riderLat ?? this.riderLat,
    riderLng: riderLng ?? this.riderLng,
    locationUpdatedAt: locationUpdatedAt ?? this.locationUpdatedAt,
    items: items,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'dateLabel': dateLabel,
    'subtotal': subtotal,
    'deliveryFee': deliveryFee,
    'total': total,
    'status': status,
    'milestoneStep': milestoneStep,
    'customerName': customerName,
    'phone': phone,
    'deliveryAddress': deliveryAddress,
    'deliveryCity': deliveryCity,
    'deliverySlot': deliverySlot,
    'paymentMethod': paymentMethod,
    'deliveryNote': deliveryNote,
    'pickupLat': pickupLat,
    'pickupLng': pickupLng,
    'deliveryLat': deliveryLat,
    'deliveryLng': deliveryLng,
    'riderLat': riderLat,
    'riderLng': riderLng,
    'locationUpdatedAt': locationUpdatedAt,
    'items': items.map((e) => e.toJson()).toList(),
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    dateLabel: json['dateLabel'] as String,
    subtotal: json['subtotal'] as int,
    deliveryFee: json['deliveryFee'] as int,
    total: json['total'] as int,
    status: json['status'] as String,
    milestoneStep: json['milestoneStep'] as int,
    customerName: json['customerName'] as String,
    phone: json['phone'] as String,
    deliveryAddress: json['deliveryAddress'] as String,
    deliveryCity: json['deliveryCity'] as String,
    deliverySlot: json['deliverySlot'] as String,
    paymentMethod: json['paymentMethod'] as String,
    deliveryNote: json['deliveryNote'] as String?,
    pickupLat: (json['pickupLat'] as num?)?.toDouble() ?? 27.7172,
    pickupLng: (json['pickupLng'] as num?)?.toDouble() ?? 85.3240,
    deliveryLat: (json['deliveryLat'] as num?)?.toDouble(),
    deliveryLng: (json['deliveryLng'] as num?)?.toDouble(),
    riderLat: (json['riderLat'] as num?)?.toDouble(),
    riderLng: (json['riderLng'] as num?)?.toDouble(),
    locationUpdatedAt: json['locationUpdatedAt'] as String?,
    items: (json['items'] as List<dynamic>)
        .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.address,
    required this.district,
    required this.isDefault,
  });

  final int id;
  final String label;
  final String name;
  final String phone;
  final String address;
  final String district;
  final bool isDefault;

  SavedAddress copyWith({bool? isDefault}) => SavedAddress(
    id: id,
    label: label,
    name: name,
    phone: phone,
    address: address,
    district: district,
    isDefault: isDefault ?? this.isDefault,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'name': name,
    'phone': phone,
    'address': address,
    'district': district,
    'isDefault': isDefault,
  };

  factory SavedAddress.fromJson(Map<String, dynamic> json) => SavedAddress(
    id: json['id'] as int,
    label: json['label'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String,
    address: json['address'] as String,
    district: json['district'] as String? ?? '',
    isDefault: json['isDefault'] as bool? ?? false,
  );
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    required this.timeLabel,
  });

  final int id;
  final String title;
  final String message;
  final bool read;
  final String timeLabel;

  NotificationItem copyWith({bool? read}) => NotificationItem(
    id: id,
    title: title,
    message: message,
    read: read ?? this.read,
    timeLabel: timeLabel,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'message': message,
    'read': read,
    'timeLabel': timeLabel,
  };

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
    id: json['id'] as int,
    title: json['title'] as String,
    message: json['message'] as String,
    read: json['read'] as bool,
    timeLabel: json['timeLabel'] as String,
  );
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.subject,
    required this.status,
    required this.dateLabel,
    required this.message,
    this.relatedOrderId,
    this.adminReply,
  });

  final String id;
  final String subject;
  final String status;
  final String dateLabel;
  final String message;
  final String? relatedOrderId;
  final String? adminReply;

  Map<String, dynamic> toJson() => {
    'id': id,
    'subject': subject,
    'status': status,
    'dateLabel': dateLabel,
    'message': message,
    'relatedOrderId': relatedOrderId,
    'adminReply': adminReply,
  };

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
    id: json['id'] as String,
    subject: json['subject'] as String,
    status: json['status'] as String,
    dateLabel: json['dateLabel'] as String,
    message: json['message'] as String,
    relatedOrderId: json['relatedOrderId'] as String?,
    adminReply: json['adminReply'] as String?,
  );
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.time,
  });

  final int id;
  final String sender;
  final String text;
  final String time;

  Map<String, dynamic> toJson() => {
    'id': id,
    'sender': sender,
    'text': text,
    'time': time,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as int,
    sender: json['sender'] as String,
    text: json['text'] as String,
    time: json['time'] as String,
  );
}

class HeroSlide {
  const HeroSlide({
    required this.id,
    required this.eyebrow,
    required this.titleLine1,
    required this.titleLine2,
    required this.highlight,
    required this.description,
    required this.ctaLabel,
    required this.ctaHref,
    required this.badgeText,
    required this.image,
    required this.status,
    required this.sortOrder,
  });

  final String id;
  final String eyebrow;
  final String titleLine1;
  final String titleLine2;
  final String highlight;
  final String description;
  final String ctaLabel;
  final String ctaHref;
  final String badgeText;
  final String image;
  final String status;
  final int sortOrder;

  HeroSlide copyWith({String? status, int? sortOrder}) => HeroSlide(
    id: id,
    eyebrow: eyebrow,
    titleLine1: titleLine1,
    titleLine2: titleLine2,
    highlight: highlight,
    description: description,
    ctaLabel: ctaLabel,
    ctaHref: ctaHref,
    badgeText: badgeText,
    image: image,
    status: status ?? this.status,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'eyebrow': eyebrow,
    'titleLine1': titleLine1,
    'titleLine2': titleLine2,
    'highlight': highlight,
    'description': description,
    'ctaLabel': ctaLabel,
    'ctaHref': ctaHref,
    'badgeText': badgeText,
    'image': image,
    'status': status,
    'sortOrder': sortOrder,
  };

  factory HeroSlide.fromJson(Map<String, dynamic> json) => HeroSlide(
    id: json['id'] as String,
    eyebrow: json['eyebrow'] as String,
    titleLine1: json['titleLine1'] as String,
    titleLine2: json['titleLine2'] as String,
    highlight: json['highlight'] as String,
    description: json['description'] as String,
    ctaLabel: json['ctaLabel'] as String,
    ctaHref: json['ctaHref'] as String,
    badgeText: json['badgeText'] as String,
    image: json['image'] as String,
    status: json['status'] as String,
    sortOrder: json['sortOrder'] as int,
  );
}

class CmsPage {
  const CmsPage({
    required this.id,
    required this.title,
    required this.slug,
    required this.status,
    required this.template,
    required this.eyebrow,
    required this.excerpt,
    required this.content,
    required this.ctaLabel,
    required this.ctaHref,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String slug;
  final String status;
  final String template;
  final String eyebrow;
  final String excerpt;
  final String content;
  final String ctaLabel;
  final String ctaHref;
  final String updatedAt;

  CmsPage copyWith({String? status}) => CmsPage(
    id: id,
    title: title,
    slug: slug,
    status: status ?? this.status,
    template: template,
    eyebrow: eyebrow,
    excerpt: excerpt,
    content: content,
    ctaLabel: ctaLabel,
    ctaHref: ctaHref,
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'slug': slug,
    'status': status,
    'template': template,
    'eyebrow': eyebrow,
    'excerpt': excerpt,
    'content': content,
    'ctaLabel': ctaLabel,
    'ctaHref': ctaHref,
    'updatedAt': updatedAt,
  };

  factory CmsPage.fromJson(Map<String, dynamic> json) => CmsPage(
    id: json['id'] as String,
    title: json['title'] as String,
    slug: json['slug'] as String,
    status: json['status'] as String,
    template: json['template'] as String,
    eyebrow: json['eyebrow'] as String,
    excerpt: json['excerpt'] as String,
    content: json['content'] as String,
    ctaLabel: json['ctaLabel'] as String,
    ctaHref: json['ctaHref'] as String,
    updatedAt: json['updatedAt'] as String,
  );
}

class ManagementRecord {
  const ManagementRecord({
    required this.id,
    required this.section,
    required this.name,
    required this.detail,
    required this.value,
    required this.status,
    required this.date,
  });

  final String id;
  final String section;
  final String name;
  final String detail;
  final String value;
  final String status;
  final String date;

  Map<String, dynamic> toJson() => {
    'id': id,
    'section': section,
    'name': name,
    'detail': detail,
    'value': value,
    'status': status,
    'date': date,
  };

  factory ManagementRecord.fromJson(Map<String, dynamic> json) => ManagementRecord(
    id: json['id'] as String,
    section: json['section'] as String,
    name: json['name'] as String,
    detail: json['detail'] as String,
    value: json['value'] as String,
    status: json['status'] as String,
    date: json['date'] as String,
  );
}

class DeliveryPartnerProfile {
  const DeliveryPartnerProfile({
    required this.userId,
    required this.name,
    required this.phone,
    required this.vehicle,
    required this.zone,
    required this.online,
    required this.rating,
    required this.totalDeliveries,
  });

  final int userId;
  final String name;
  final String phone;
  final String vehicle;
  final String zone;
  final bool online;
  final double rating;
  final int totalDeliveries;

  DeliveryPartnerProfile copyWith({
    String? name,
    String? phone,
    String? vehicle,
    String? zone,
    bool? online,
  }) => DeliveryPartnerProfile(
    userId: userId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    vehicle: vehicle ?? this.vehicle,
    zone: zone ?? this.zone,
    online: online ?? this.online,
    rating: rating,
    totalDeliveries: totalDeliveries,
  );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'phone': phone,
    'vehicle': vehicle,
    'zone': zone,
    'online': online,
    'rating': rating,
    'totalDeliveries': totalDeliveries,
  };

  factory DeliveryPartnerProfile.fromJson(Map<String, dynamic> json) => DeliveryPartnerProfile(
    userId: json['userId'] as int,
    name: json['name'] as String,
    phone: json['phone'] as String,
    vehicle: json['vehicle'] as String,
    zone: json['zone'] as String,
    online: json['online'] as bool,
    rating: (json['rating'] as num).toDouble(),
    totalDeliveries: json['totalDeliveries'] as int,
  );
}

class CartTotals {
  const CartTotals({
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.itemCount,
  });

  final int subtotal;
  final int deliveryFee;
  final int total;
  final int itemCount;
}

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final UserProfile user;

  Map<String, dynamic> toJson() => {
    'token': token,
    'user': user.toJson(),
  };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    token: json['token'] as String,
    user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
  );
}

class CartState {
  const CartState({
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  final List<CartLine> items;
  final int subtotal;
  final int deliveryFee;
  final int total;

  factory CartState.fromJson(Map<String, dynamic> json) => CartState(
    items: ((json['items'] as List<dynamic>?) ?? const [])
        .map((e) => CartLine.fromJson(e as Map<String, dynamic>))
        .toList(),
    subtotal: json['subtotal'] as int? ?? 0,
    deliveryFee: json['deliveryFee'] as int? ?? 0,
    total: json['total'] as int? ?? 0,
  );
}
