import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:uts_kelompok1/services/appwrite_service.dart';
import 'package:uts_kelompok1/config/appwrite_constants.dart';
import 'package:uts_kelompok1/models/app_models.dart';

class NotificationProvider extends ChangeNotifier {
  final AppwriteService _appwriteService = AppwriteService();
  
  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Fetch user's notifications
  Future<void> fetchNotifications(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _appwriteService.listDocuments(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.notificationsCollection,
        queries: [
          Query.equal('userId', userId),
          Query.orderDesc('\$createdAt'),
        ],
      );

      _notifications = result.documents.map((doc) => AppNotification.fromJson(doc.data)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load notifications: ${e.toString()}';
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new notification
  Future<bool> createNotification({
    required String userId,
    required String type,
    required String title,
    required String message,
    bool hasGreenDot = false,
    String? actionUrl,
  }) async {
    try {
      final doc = await _appwriteService.createDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.notificationsCollection,
        data: {
          'userId': userId,
          'type': type,
          'title': title,
          'message': message,
          'isRead': false,
          'hasGreenDot': hasGreenDot,
          'actionUrl': actionUrl,
        },
      );

      _notifications.insert(0, AppNotification.fromJson(doc.data));
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create notification: ${e.toString()}';
      return false;
    }
  }

  /// Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      await _appwriteService.updateDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.notificationsCollection,
        documentId: notificationId,
        data: {'isRead': true},
      );

      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = AppNotification.fromJson({
          ..._notifications[index].toJson(),
          'isRead': true,
        });
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to mark notification as read: ${e.toString()}';
      return false;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead(String userId) async {
    try {
      for (var notification in _notifications.where((n) => !n.isRead)) {
        await _appwriteService.updateDocument(
          databaseId: AppwriteConstants.databaseId,
          collectionId: AppwriteConstants.notificationsCollection,
          documentId: notification.id,
          data: {'isRead': true},
        );
      }

      await fetchNotifications(userId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to mark all as read: ${e.toString()}';
      return false;
    }
  }

  /// Delete notification
  Future<bool> deleteNotification(String notificationId) async {
    try {
      await _appwriteService.deleteDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.notificationsCollection,
        documentId: notificationId,
      );

      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete notification: ${e.toString()}';
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
