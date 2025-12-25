import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:uts_kelompok1/services/appwrite_service.dart';
import 'package:uts_kelompok1/config/appwrite_constants.dart';
import 'package:uts_kelompok1/models/app_models.dart';

class CartProvider extends ChangeNotifier {
  final AppwriteService _appwriteService = AppwriteService();
  
  List<CartItem> _cartItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _cartItems.fold(0, (sum, item) => sum + item.subtotal);

  /// Fetch user's cart items
  Future<void> fetchCartItems(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.cartCollection,
        queries: [Query.equal('userId', userId)],
      );

      // Fetch product details for each cart item
      List<CartItem> items = [];
      for (var doc in result.documents) {
        final cartData = doc.data;
        
        // Extract product ID and product data from relationship field
        String? productId;
        Product? product;
        final productField = cartData['product'];
        
        if (productField is String) {
          productId = productField;
        } else if (productField is Map<String, dynamic>) {
          // Product is already expanded in the response
          productId = productField['\$id'] ?? productField['id'];
          try {
            product = Product.fromJson(productField);
          } catch (e) {
            product = null;
          }
        } else if (productField is List && productField.isNotEmpty) {
          // If it's a list, take the first item
          final firstItem = productField.first;
          if (firstItem is String) {
            productId = firstItem;
          } else if (firstItem is Map<String, dynamic>) {
            productId = firstItem['\$id'] ?? firstItem['id'];
            try {
              product = Product.fromJson(firstItem);
            } catch (e) {
              product = null;
            }
          }
        }
        
        if (productId == null || productId.isEmpty) {
          // Skip this cart item if we can't get the product ID
          continue;
        }
        
        // Only fetch product if we don't already have it from the response
        if (product == null) {
          try {
            final productDoc = await _appwriteService.getDocument(
              databaseId: AppwriteConstants.databaseId,
              collectionId: AppwriteConstants.productsCollection,
              documentId: productId,
            );
            product = Product.fromJson(productDoc.data);
          } catch (e) {
            // If product fetch fails, continue without product details
            product = null;
          }
        }

        // Add product to cart data
        final enrichedData = {
          ...cartData,
          if (product != null) 'product': product.toJson(),
        };

        try {
          final cartItem = CartItem.fromJson(enrichedData);
          items.add(cartItem);
        } catch (e) {
          // Skip this cart item if there's an error parsing it
          continue;
        }
      }

      print('Total cart items parsed: ${items.length}');
      _cartItems = items;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load cart: ${e?.toString() ?? 'Unknown error'}';
      _cartItems = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add item to cart
  Future<bool> addToCart({
    required String userId,
    required String productId,
    required double price,
    int quantity = 1,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if item already exists in cart
      final existingIndex = _cartItems.indexWhere((item) => item.productId == productId);
      
      if (existingIndex != -1) {
        // Update quantity if item exists
        final existingItem = _cartItems[existingIndex];
        await updateCartItemQuantity(
          existingItem.id,
          existingItem.quantity + quantity,
        );
      } else {
        // Create new cart item
        final doc = await _appwriteService.createDocument(
          databaseId: AppwriteConstants.databaseId,
          collectionId: AppwriteConstants.cartCollection,
          data: {
            'userId': userId,
            'product': productId,
            'quantity': quantity,
            'price': price,
          },
        );

        _cartItems.add(CartItem.fromJson(doc.data));
      }

      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add to cart: ${e?.toString() ?? 'Unknown error'}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update cart item quantity
  Future<bool> updateCartItemQuantity(String cartItemId, int quantity) async {
    try {
      if (quantity <= 0) {
        return await removeFromCart(cartItemId);
      }

      await _appwriteService.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.cartCollection,
        documentId: cartItemId,
        data: {'quantity': quantity},
      );

      final index = _cartItems.indexWhere((item) => item.id == cartItemId);
      if (index != -1) {
        // Update the quantity in place to preserve all existing data
        final updatedItem = CartItem(
          id: _cartItems[index].id,
          userId: _cartItems[index].userId,
          productId: _cartItems[index].productId,
          quantity: quantity,
          price: _cartItems[index].price,
          product: _cartItems[index].product,
          createdAt: _cartItems[index].createdAt,
          updatedAt: _cartItems[index].updatedAt,
        );
        _cartItems[index] = updatedItem;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update quantity: ${e?.toString() ?? 'Unknown error'}';
      notifyListeners();
      return false;
    }
  }

  /// Remove item from cart
  Future<bool> removeFromCart(String cartItemId) async {
    try {
      await _appwriteService.deleteDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.cartCollection,
        documentId: cartItemId,
      );

      _cartItems.removeWhere((item) => item.id == cartItemId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to remove item: ${e?.toString() ?? 'Unknown error'}';
      notifyListeners();
      return false;
    }
  }

  /// Clear entire cart
  Future<bool> clearCart(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      for (var item in _cartItems) {
        await _appwriteService.deleteDocument(
          databaseId: AppwriteConstants.databaseId,
          collectionId: AppwriteConstants.cartCollection,
          documentId: item.id,
        );
      }

      _cartItems.clear();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to clear cart: ${e?.toString() ?? 'Unknown error'}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
