import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:uts_kelompok1/services/appwrite_service.dart';
import 'package:uts_kelompok1/config/appwrite_constants.dart';
import 'package:uts_kelompok1/models/app_models.dart';

class WishlistProvider extends ChangeNotifier {
  final AppwriteService _appwriteService = AppwriteService();
  
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<WishlistItem> get wishlistItems => _wishlistItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _wishlistItems.length;

  /// Fetch user's wishlist
  Future<void> fetchWishlist(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.wishlistCollection,
        queries: [
          Query.equal('userId', userId),
          Query.orderDesc('\$createdAt'),
        ],
      );

      _wishlistItems = result.documents.map((doc) => WishlistItem.fromJson(doc.data)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load wishlist: ${e.toString()}';
      _wishlistItems = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add item to wishlist
  Future<bool> addToWishlist({
    required String userId,
    required String productId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if already in wishlist
      if (isInWishlist(productId)) {
        _errorMessage = 'Item already in wishlist';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final doc = await _appwriteService.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.wishlistCollection,
        data: {
          'userId': userId,
          'product': productId,
        },
      );

      _wishlistItems.insert(0, WishlistItem.fromJson(doc.data));
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add to wishlist: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Remove item from wishlist
  Future<bool> removeFromWishlist(String wishlistItemId) async {
    try {
      await _appwriteService.deleteDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.wishlistCollection,
        documentId: wishlistItemId,
      );

      _wishlistItems.removeWhere((item) => item.id == wishlistItemId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to remove from wishlist: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Toggle wishlist status for a product
  Future<bool> toggleWishlist({
    required String userId,
    required String productId,
  }) async {
    final existingItem = _wishlistItems.firstWhere(
      (item) => item.product?.id == productId || item.productId == productId,
      orElse: () => WishlistItem(
        id: '',
        userId: '',
        productId: '',
        createdAt: DateTime.now(),
      ),
    );

    if (existingItem.id.isNotEmpty) {
      return await removeFromWishlist(existingItem.id);
    } else {
      return await addToWishlist(userId: userId, productId: productId);
    }
  }

  /// Check if product is in wishlist
  bool isInWishlist(String productId) {
    return _wishlistItems.any((item) => item.product?.id == productId || item.productId == productId);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
