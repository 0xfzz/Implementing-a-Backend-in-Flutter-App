import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' as models;
import 'package:uts_kelompok1/services/appwrite_service.dart';

class AuthProvider extends ChangeNotifier {
  final AppwriteService _appwriteService = AppwriteService();
  
  models.User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  models.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  /// Initialize and check if user is already logged in
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = await _appwriteService.getCurrentUser();
      _errorMessage = null;
    } catch (e) {
      _currentUser = null;
      _errorMessage = null; // No error if not logged in
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register new user
  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final name = '$firstName $lastName';
      _currentUser = await _appwriteService.register(
        email: email,
        password: password,
        name: name,
      );
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _appwriteService.login(email: email, password: password);
      _currentUser = await _appwriteService.getCurrentUser();
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _appwriteService.logout();
      _currentUser = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = _parseError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Request password reset
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _appwriteService.forgotPassword(email: email);
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update user name
  Future<bool> updateName(String name) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _appwriteService.updateName(name);
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update password
  Future<bool> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _appwriteService.updatePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Parse error messages
  String _parseError(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    
    if (errorStr.contains('user_already_exists')) {
      return 'An account with this email already exists';
    } else if (errorStr.contains('invalid credentials') || 
               errorStr.contains('invalid email or password') ||
               errorStr.contains('wrong email or password')) {
      return 'Invalid email or password';
    } else if (errorStr.contains('user_not_found') || 
               errorStr.contains('user with the requested id could not be found')) {
      return 'No account found with this email. Please create an account first.';
    } else if (errorStr.contains('password') && errorStr.contains('8')) {
      return 'Password must be at least 8 characters';
    } else if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your connection';
    } else {
      return 'An error occurred: ${error.toString()}';
    }
  }
}
