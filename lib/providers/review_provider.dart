import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:uts_kelompok1/services/appwrite_service.dart';
import 'package:uts_kelompok1/config/appwrite_constants.dart';
import 'package:uts_kelompok1/models/app_models.dart';

class ReviewProvider extends ChangeNotifier {
  final AppwriteService _appwriteService = AppwriteService();
  
  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetch reviews for a product
  Future<void> fetchProductReviews(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.reviewsCollection,
        queries: [
          Query.equal('productId', productId),
          Query.orderDesc('\$createdAt'),
        ],
      );

      _reviews = result.documents.map((doc) => Review.fromJson(doc.data)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load reviews: ${e.toString()}';
      _reviews = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new review
  Future<bool> createReview({
    required String productId,
    required String userId,
    required double rating,
    required String comment,
    required String userName,
    String? userAvatar,
    String? title,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final doc = await _appwriteService.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.reviewsCollection,
        data: {
          'productId': productId,
          'userId': userId,
          'rating': rating,
          'title': title,
          'comment': comment,
          'isVerified': false,
          'userName': userName,
          'userAvatar': userAvatar,
        },
      );

      _reviews.insert(0, Review.fromJson(doc.data));
      
      // Update product's average rating and review count
      await _updateProductRating(productId);

      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to submit review: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update product's average rating
  Future<void> _updateProductRating(String productId) async {
    try {
      // Fetch all reviews for this product
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.reviewsCollection,
        queries: [Query.equal('productId', productId)],
      );

      final reviews = result.documents.map((doc) => Review.fromJson(doc.data)).toList();
      
      if (reviews.isNotEmpty) {
        final totalRating = reviews.fold<double>(0, (sum, review) => sum + review.rating);
        final averageRating = totalRating / reviews.length;

        // Update product document
        await _appwriteService.updateDocument(
          databaseId: AppwriteConstants.databaseId,
          collectionId: AppwriteConstants.productsCollection,
          documentId: productId,
          data: {
            'averageRating': averageRating,
            'reviewCount': reviews.length,
          },
        );
      }
    } catch (e) {
      // Silent fail - don't block review submission
      print('Failed to update product rating: $e');
    }
  }

  /// Delete a review
  Future<bool> deleteReview(String reviewId, String productId) async {
    try {
      await _appwriteService.deleteDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.reviewsCollection,
        documentId: reviewId,
      );

      _reviews.removeWhere((review) => review.id == reviewId);
      
      // Update product's average rating
      await _updateProductRating(productId);

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete review: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
