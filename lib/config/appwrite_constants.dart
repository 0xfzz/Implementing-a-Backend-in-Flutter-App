// Appwrite Configuration Constants
class AppwriteConstants {
  // Your Appwrite Endpoint and Project ID
  static const String endpoint = 'https://nyc.cloud.appwrite.io/v1';
  static const String projectId = '693bd51e00150ca71ede';

  // Database IDs (Update these after creating your database in Appwrite Console)
  static const String databaseId = '693bd56300372b79c2c9';

  // Collection IDs (Update these after creating collections)
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String categoriesCollection = 'categories';
  static const String cartCollection = 'carts';
  static const String ordersCollection = 'orders';
  static const String reviewsCollection = 'reviews';
  static const String notificationsCollection = 'notifications';
  static const String messagesCollection = 'messages';
  static const String addressesCollection = 'addresses';
  static const String wishlistCollection = 'wishlists';

  // Storage Bucket IDs (Update these after creating buckets)
  static const String productImagesBucket = '693c0b18d89a0d077a6b';
  static const String userAvatarsBucket = '693c0b18d89a0d077a6b';
  static const String chatImagesBucket = '693c0b18d89a0d077a6b';

  // OAuth Callback
  static const String callbackUrlScheme = 'appwrite-callback-$projectId';
}
