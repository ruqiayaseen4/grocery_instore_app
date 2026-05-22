import 'api_paths.dart';  // Add this import

class AppConstants {
  // App Info
  static const String appName = "Bint-e-Yaseen Grocery";
  static const String appVersion = "1.0.0";
  static const int splashDelaySeconds = 3;

  // Firestore Collections (linked with api_paths.dart)
  static const String colUsers = ApiPaths.users;
  static const String colProducts = ApiPaths.products;
  static const String colOrders = ApiPaths.orders;
  static const String colCategories = ApiPaths.categories;
  static const String colPromotions = ApiPaths.promotions;
  static const String colSuppliers = ApiPaths.suppliers;
  static const String colInventoryLogs = ApiPaths.inventoryLogs;
  static const String colCart = ApiPaths.cart;
  static const String colReviews = ApiPaths.reviews;

  // Shared Preferences Keys
  static const String prefUserId = "user_id";
  static const String prefUserRole = "user_role";
  static const String prefUserName = "user_name";
  static const String prefUserEmail = "user_email";
  static const String prefRememberedEmail = "remembered_email";
  static const String prefIsLoggedIn = "is_logged_in";
  static const String prefAuthToken = "auth_token";

  // Limits
  static const int defaultPageSize = 20;
  static const int maxQuickAccessItems = 10;
  static const int maxCartItems = 50;
  static const int minSearchLength = 2;

  // Date Formats
  static const String dateFormatDisplay = "MMM dd, yyyy";
  static const String dateFormatApi = "yyyy-MM-dd";
  static const String dateTimeFormatDisplay = "MMM dd, yyyy hh:mm a";
  static const String timeFormatDisplay = "hh:mm a";

  // Order Statuses
  static const List<String> orderStatuses = [
    'pending',
    'confirmed',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
    'refunded'
  ];

  // Payment Methods
  static const List<String> paymentMethods = [
    'cash',
    'credit_card',
    'debit_card',
    'mobile_wallet',
    'bank_transfer'
  ];

  // User Roles
  static const String roleAdmin = 'admin';
  static const String roleCustomer = 'customer';
  static const String roleDeliveryBoy = 'delivery_boy';

  // API Endpoints (if using REST API)
  static const String baseUrl = "https://api.binteyaseen.com/v1";
  static const String apiProducts = "$baseUrl/products";
  static const String apiCategories = "$baseUrl/categories";
  static const String apiOrders = "$baseUrl/orders";
  static const String apiUsers = "$baseUrl/users";

  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 24);
  static const Duration otpExpiryDuration = Duration(minutes: 5);

  // Error Messages
  static const String errorGeneric = "Something went wrong. Please try again.";
  static const String errorNetwork = "No internet connection. Please check your network.";
  static const String errorAuth = "Authentication failed. Please sign in again.";
  static const String errorTimeout = "Request timed out. Please try again.";
}