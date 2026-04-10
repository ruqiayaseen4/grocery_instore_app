class AppConstants {
  // App
  static const String appVersion = "1.0.0";
  static const int splashDelaySeconds = 3;

  // Firestore collections
  static const String colUsers = "users";
  static const String colProducts = "products";
  static const String colOrders = "orders";
  static const String colCustomers = "customers";
  static const String colSuppliers = "suppliers";
  static const String colPromotions = "promotions";
  static const String colInventoryLogs = "inventory_logs";

  // Shared preferences keys (if you use shared_preferences)
  static const String prefUserId = "user_id";
  static const String prefUserRole = "user_role";
  static const String prefUserName = "user_name";

  // Limits
  static const int defaultPageSize = 20;
  static const int maxQuickAccessItems = 10;

  // Date formats
  static const String dateFormatDisplay = "MMM dd, yyyy";
  static const String dateFormatApi = "yyyy-MM-dd";
}