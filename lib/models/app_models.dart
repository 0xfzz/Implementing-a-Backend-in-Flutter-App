class Product {
  final String id;
  final String name;
  final String slug;
  final String description;
  final double price;
  final String categoryId;
  final int stock;
  final bool isAvailable;
  final bool isFeatured;
  final String unit;
  final String? sku;
  final double? averageRating;
  final int reviewCount;
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    required this.categoryId,
    this.stock = 0,
    this.isAvailable = true,
    this.isFeatured = false,
    this.unit = 'kg',
    this.sku,
    this.averageRating,
    this.reviewCount = 0,
    this.imageUrls = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['\$id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      categoryId: _extractCategoryId(json['category']) ?? json['categoryId'] ?? '',
      stock: json['stock'] ?? 0,
      isAvailable: json['isAvailable'] ?? true,
      isFeatured: json['isFeatured'] ?? false,
      unit: json['unit'] ?? 'kg',
      sku: json['sku'],
      averageRating: json['averageRating']?.toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'])
          : [],
      createdAt: json['\$createdAt'] != null 
          ? DateTime.parse(json['\$createdAt'])
          : json['createdAt'] != null 
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      updatedAt: json['\$updatedAt'] != null 
          ? DateTime.parse(json['\$updatedAt'])
          : json['updatedAt'] != null 
              ? DateTime.parse(json['updatedAt'])
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'price': price,
      'categoryId': categoryId,
      'stock': stock,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'unit': unit,
      'sku': sku,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'imageUrls': imageUrls,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Helper function to extract category ID from relationship object or string
  static String? _extractCategoryId(dynamic category) {
    if (category == null) return null;
    if (category is String) return category;
    if (category is Map<String, dynamic>) {
      return category['\$id'] ?? category['id'];
    }
    return null;
  }

  String get formattedPrice => '\$${price.toStringAsFixed(1)}';
  String get primaryImage => imageUrls.isNotEmpty ? imageUrls.first : '';
}

class Category {
  final String id;
  final String name;
  final String slug;
  final String? icon;
  int itemCount;
  final String? description;
  final String? imageUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.itemCount = 0,
    this.description,
    this.imageUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['\$id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      icon: json['icon'],
      itemCount: json['itemCount'] ?? 0,
      description: json['description'],
      imageUrl: json['imageUrl'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['\$createdAt']),
      updatedAt: DateTime.parse(json['\$updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'slug': slug,
      'icon': icon,
      'itemCount': itemCount,
      'description': description,
      'imageUrl': imageUrl,
      'isActive': isActive,
    };
  }
}

class CartItem {
  final String id;
  final String userId;
  final String productId;
  final int quantity;
  final double price;
  final Product? product;
  final DateTime createdAt;
  final DateTime updatedAt;

  CartItem({
    required this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
    required this.price,
    this.product,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    // Extract productId from the 'product' field which can be String, Map, or List
    String productId = '';
    final productField = json['product'];
    if (productField is String) {
      productId = productField;
    } else if (productField is Map<String, dynamic>) {
      productId = productField['\$id'] ?? productField['id'] ?? '';
    } else if (productField is List && productField.isNotEmpty) {
      final firstItem = productField.first;
      if (firstItem is String) {
        productId = firstItem;
      } else if (firstItem is Map<String, dynamic>) {
        productId = firstItem['\$id'] ?? firstItem['id'] ?? '';
      }
    }

    return CartItem(
      id: json['\$id'] ?? '',
      userId: json['userId'] ?? '',
      productId: productId,
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      product: productField is Map<String, dynamic> ? Product.fromJson(productField) : null,
      createdAt: json['\$createdAt'] != null ? DateTime.parse(json['\$createdAt']) : DateTime.now(),
      updatedAt: json['\$updatedAt'] != null ? DateTime.parse(json['\$updatedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '\$id': id,
      'userId': userId,
      'product': product?.toJson() ?? productId,
      'quantity': quantity,
      'price': price,
      '\$createdAt': createdAt.toIso8601String(),
      '\$updatedAt': updatedAt.toIso8601String(),
    };
  }

  double get subtotal => price * quantity;
}

class Order {
  final String id;
  final String orderNumber;
  final String userId;
  final String status;
  final String paymentMethod;
  final String paymentStatus;
  final double subtotal;
  final double shippingCost;
  final double tax;
  final double discount;
  final double total;
  final String shippingAddress;
  final String? notes;
  final List<OrderItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.subtotal,
    this.shippingCost = 0,
    this.tax = 0,
    this.discount = 0,
    required this.total,
    required this.shippingAddress,
    this.notes,
    this.items = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['\$id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      userId: json['userId'] ?? '',
      status: json['status'] ?? 'PENDING',
      paymentMethod: json['paymentMethod'] ?? '',
      paymentStatus: json['paymentStatus'] ?? 'PENDING',
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      shippingCost: (json['shippingCost'] ?? 0).toDouble(),
      tax: (json['tax'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      shippingAddress: json['shippingAddress'] ?? '',
      notes: json['notes'],
      items: json['items'] != null
          ? (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList()
          : [],
      createdAt: DateTime.parse(json['\$createdAt']),
      updatedAt: DateTime.parse(json['\$updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderNumber': orderNumber,
      'userId': userId,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'tax': tax,
      'discount': discount,
      'total': total,
      'shippingAddress': shippingAddress,
      'notes': notes,
    };
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double subtotal;
  final String? imageUrl;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
      'imageUrl': imageUrl,
    };
  }
}

class Review {
  final String id;
  final String productId;
  final String userId;
  final double rating;
  final String? title;
  final String comment;
  final bool isVerified;
  final String userName;
  final String? userAvatar;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    this.title,
    required this.comment,
    this.isVerified = false,
    required this.userName,
    this.userAvatar,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['\$id'] ?? '',
      productId: json['productId'] ?? '',
      userId: json['userId'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      title: json['title'],
      comment: json['comment'] ?? '',
      isVerified: json['isVerified'] ?? false,
      userName: json['userName'] ?? '',
      userAvatar: json['userAvatar'],
      createdAt: DateTime.parse(json['\$createdAt']),
      updatedAt: DateTime.parse(json['\$updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'userId': userId,
      'rating': rating,
      'title': title,
      'comment': comment,
      'isVerified': isVerified,
      'userName': userName,
      'userAvatar': userAvatar,
    };
  }

  String get formattedDate {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${createdAt.day} ${months[createdAt.month - 1]} ${createdAt.year}';
  }
}

class AppNotification {
  final String id;
  final String userId;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final bool hasGreenDot;
  final String? actionUrl;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.isRead = false,
    this.hasGreenDot = false,
    this.actionUrl,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['\$id'] ?? '',
      userId: json['userId'] ?? '',
      type: json['type'] ?? 'SYSTEM',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      hasGreenDot: json['hasGreenDot'] ?? false,
      actionUrl: json['actionUrl'],
      createdAt: DateTime.parse(json['\$createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'type': type,
      'title': title,
      'message': message,
      'isRead': isRead,
      'hasGreenDot': hasGreenDot,
      'actionUrl': actionUrl,
    };
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

class WishlistItem {
  final String id;
  final String userId;
  final String productId;
  final Product? product;
  final DateTime createdAt;

  WishlistItem({
    required this.id,
    required this.userId,
    required this.productId,
    this.product,
    required this.createdAt,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    // Extract productId from the 'product' field which can be String, Map, or List
    String productId = '';
    final productField = json['product'];
    if (productField is String) {
      productId = productField;
    } else if (productField is Map<String, dynamic>) {
      productId = productField['\$id'] ?? productField['id'] ?? '';
    } else if (productField is List && productField.isNotEmpty) {
      final firstItem = productField.first;
      if (firstItem is String) {
        productId = firstItem;
      } else if (firstItem is Map<String, dynamic>) {
        productId = firstItem['\$id'] ?? firstItem['id'] ?? '';
      }
    }

    return WishlistItem(
      id: json['\$id'] ?? '',
      userId: json['userId'] ?? '',
      productId: productId,
      product: productField is Map<String, dynamic> ? Product.fromJson(productField) : null,
      createdAt: json['\$createdAt'] != null ? DateTime.parse(json['\$createdAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '\$id': id,
      'userId': userId,
      'product': product?.toJson() ?? productId,
      '\$createdAt': createdAt.toIso8601String(),
    };
  }
}

class Address {
  final String id;
  final String userId;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String street;
  final String city;
  final String? state;
  final String zipCode;
  final String country;
  final bool isDefault;
  final String type;
  final DateTime createdAt;
  final DateTime updatedAt;

  Address({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    required this.street,
    required this.city,
    this.state,
    required this.zipCode,
    this.country = 'USA',
    this.isDefault = false,
    this.type = 'SHIPPING',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['\$id'] ?? '',
      userId: json['userId'] ?? '',
      fullName: json['fullName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      email: json['email'],
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'],
      zipCode: json['zipCode'] ?? '',
      country: json['country'] ?? 'USA',
      isDefault: json['isDefault'] ?? false,
      type: json['type'] ?? 'SHIPPING',
      createdAt: DateTime.parse(json['\$createdAt']),
      updatedAt: DateTime.parse(json['\$updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'email': email,
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
      'isDefault': isDefault,
      'type': type,
    };
  }

  String get fullAddress => '$street, $city${state != null ? ', $state' : ''} $zipCode, $country';
}
