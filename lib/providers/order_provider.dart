import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:uts_kelompok1/services/appwrite_service.dart';
import 'package:uts_kelompok1/config/appwrite_constants.dart';
import 'package:uts_kelompok1/models/app_models.dart';

class OrderProvider extends ChangeNotifier {
  final AppwriteService _appwriteService = AppwriteService();
  
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetch user's orders
  Future<void> fetchOrders(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ordersCollection,
        queries: [
          Query.equal('userId', userId),
          Query.orderDesc('\$createdAt'),
        ],
      );

      _orders = result.documents.map((doc) => Order.fromJson(doc.data)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load orders: ${e.toString()}';
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create new order
  Future<Order?> createOrder({
    required String userId,
    required List<CartItem> cartItems,
    required String shippingAddress,
    required String paymentMethod,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Calculate totals
      final subtotal = cartItems.fold<double>(0, (sum, item) => sum + item.subtotal);
      final shippingCost = 5.0;
      final tax = subtotal * 0.08; // 8% tax
      final total = subtotal + shippingCost + tax;

      // Generate order number
      final orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch}';

      // Prepare order items
      final items = cartItems.map((item) => OrderItem(
        productId: item.productId,
        productName: item.product?.name ?? 'Product',
        quantity: item.quantity,
        price: item.price,
        subtotal: item.subtotal,
        imageUrl: item.product?.primaryImage,
      ).toJson()).toList();

      // Create order document
      final doc = await _appwriteService.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ordersCollection,
        data: {
          'orderNumber': orderNumber,
          'userId': userId,
          'status': 'PENDING',
          'paymentMethod': paymentMethod,
          'paymentStatus': 'PENDING',
          'subtotal': subtotal,
          'shippingCost': shippingCost,
          'tax': tax,
          'discount': 0,
          'total': total,
          'shippingAddress': shippingAddress,
          'notes': notes,
          'items': items,
        },
      );

      final order = Order.fromJson(doc.data);
      _orders.insert(0, order);
      
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _errorMessage = 'Failed to create order: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Get single order
  Future<Order?> getOrder(String orderId) async {
    try {
      final doc = await _appwriteService.getDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ordersCollection,
        documentId: orderId,
      );

      return Order.fromJson(doc.data);
    } catch (e) {
      _errorMessage = 'Failed to load order: ${e.toString()}';
      return null;
    }
  }

  /// Cancel order
  Future<bool> cancelOrder(String orderId) async {
    try {
      await _appwriteService.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.ordersCollection,
        documentId: orderId,
        data: {'status': 'CANCELLED'},
      );

      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        _orders[index] = Order.fromJson({
          ..._orders[index].toJson(),
          'status': 'CANCELLED',
        });
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to cancel order: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
