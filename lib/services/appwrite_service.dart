import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:uts_kelompok1/config/appwrite_constants.dart';

class AppwriteService {
  static final AppwriteService _instance = AppwriteService._internal();
  late Client client;
  late Account account;
  late Databases databases;
  late Storage storage;

  factory AppwriteService() {
    return _instance;
  }

  AppwriteService._internal();

  void init() {
    client = Client()
        .setEndpoint(AppwriteConstants.endpoint)
        .setProject(AppwriteConstants.projectId);

    account = Account(client);
    databases = Databases(client);
    storage = Storage(client);
  }

  // ==================== Authentication ====================

  /// Create a new user account
  Future<models.User> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      await account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );
      await login(email: email, password: password);
      return await account.get();
    } catch (e) {
      rethrow;
    }
  }

  /// Login with email and password
  Future<models.Session> login({
    required String email,
    required String password,
  }) async {
    try {
      // Delete any existing sessions first
      try {
        await account.deleteSession(sessionId: 'current');
      } catch (_) {
        // Ignore if no session exists
      }
      
      return await account.createEmailPasswordSession(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Get current logged-in user
  Future<models.User?> getCurrentUser() async {
    try {
      return await account.get();
    } catch (e) {
      return null;
    }
  }

  /// Logout current session
  Future<void> logout() async {
    try {
      await account.deleteSession(sessionId: 'current');
    } catch (e) {
      rethrow;
    }
  }

  /// Send password recovery email
  Future<void> forgotPassword({required String email}) async {
    try {
      await account.createRecovery(
        email: email,
        url: 'https://your-app.com/reset-password', // Update with your app URL
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Reset password with secret from email
  Future<void> resetPassword({
    required String userId,
    required String secret,
    required String password,
  }) async {
    try {
      await account.updateRecovery(
        userId: userId,
        secret: secret,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Update user name
  Future<models.User> updateName(String name) async {
    try {
      return await account.updateName(name: name);
    } catch (e) {
      rethrow;
    }
  }

  /// Update user email
  Future<models.User> updateEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await account.updateEmail(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Update user password
  Future<models.User> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      return await account.updatePassword(
        password: newPassword,
        oldPassword: oldPassword,
      );
    } catch (e) {
      rethrow;
    }
  }

  // ==================== Database Operations ====================

  /// Create a document
  Future<models.Document> createDocument({
    required String databaseId,
    required String collectionId,
    required Map<String, dynamic> data,
    String? documentId,
  }) async {
    try {
      return await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId ?? ID.unique(),
        data: data,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Get a document
  Future<models.Document> getDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
  }) async {
    try {
      return await databases.getDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// List documents with optional queries
  Future<models.DocumentList> listDocuments({
    required String databaseId,
    required String collectionId,
    List<String>? queries,
  }) async {
    try {
      return await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionId,
        queries: queries,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Update a document
  Future<models.Document> updateDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      return await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
        data: data,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a document
  Future<void> deleteDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
  }) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
      );
    } catch (e) {
      rethrow;
    }
  }

  // ==================== Storage Operations ====================

  /// Upload a file
  Future<models.File> uploadFile({
    required String bucketId,
    required String filePath,
    required String fileId,
  }) async {
    try {
      return await storage.createFile(
        bucketId: bucketId,
        fileId: fileId,
        file: InputFile.fromPath(path: filePath),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Get file preview URL
  String getFilePreview({
    required String bucketId,
    required String fileId,
    int? width,
    int? height,
  }) {
    return '${client.endPoint}/storage/buckets/$bucketId/files/$fileId/preview?project=${client.config['project']}&width=${width ?? 400}&height=${height ?? 400}';
  }

  /// Get file view URL
  String getFileView({
    required String bucketId,
    required String fileId,
  }) {
    return '${client.endPoint}/storage/buckets/$bucketId/files/$fileId/view?project=${client.config['project']}';
  }

  /// Delete a file
  Future<void> deleteFile({
    required String bucketId,
    required String fileId,
  }) async {
    try {
      await storage.deleteFile(
        bucketId: bucketId,
        fileId: fileId,
      );
    } catch (e) {
      rethrow;
    }
  }
}
