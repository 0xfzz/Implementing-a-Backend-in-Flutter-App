import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:uts_kelompok1/services/appwrite_service.dart';
import 'package:uts_kelompok1/config/appwrite_constants.dart';
import 'package:uts_kelompok1/models/app_models.dart';

class ProductProvider extends ChangeNotifier {
  final AppwriteService _appwriteService = AppwriteService();
  
  List<Product> _products = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetch all products
  Future<void> fetchProducts({String? categoryId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      List<String>? queries;
      if (categoryId != null) {
        queries = [Query.equal('category', categoryId)];
      }

      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.productsCollection,
        queries: queries,
      );

      _products = result.documents.map((doc) => Product.fromJson(doc.data)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load products: ${e.toString()}';
      _products = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch featured products
  Future<void> fetchFeaturedProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.productsCollection,
        queries: [
          Query.equal('isFeatured', true),
          Query.limit(10),
        ],
      );

      _products = result.documents.map((doc) => Product.fromJson(doc.data)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load featured products: ${e.toString()}';
      _products = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get single product by ID
  Future<Product?> getProduct(String productId) async {
    try {
      final doc = await _appwriteService.getDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.productsCollection,
        documentId: productId,
      );

      return Product.fromJson(doc.data);
    } catch (e) {
      _errorMessage = 'Failed to load product: ${e.toString()}';
      return null;
    }
  }

  /// Fetch all categories
  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.categoriesCollection,
      );

      _categories = result.documents.map((doc) => Category.fromJson(doc.data)).toList();

      // Calculate item count for each category by counting products
      for (var category in _categories) {
        final productCount = await _getProductCountForCategory(category.id);
        category.itemCount = productCount;
      }

      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load categories: ${e.toString()}';
      _categories = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search products
  Future<List<Product>> searchProducts(String query) async {
    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.productsCollection,
        queries: [Query.search('name', query)],
      );

      return result.documents.map((doc) => Product.fromJson(doc.data)).toList();
    } catch (e) {
      _errorMessage = 'Search failed: ${e.toString()}';
      return [];
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Get product count for a specific category
  Future<int> _getProductCountForCategory(String categoryId) async {
    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.productsCollection,
        queries: [Query.equal('category', categoryId)],
      );
      return result.documents.length;
    } catch (e) {
      // If there's an error counting, return 0
      return 0;
    }
  }
}
