/// Application constants
class AppConstants {
  // Numeric Constants
  static const double minPrice = 0.0;
  static const double minQuantity = 0.0;
  static const int minPasswordLength = 6;
  static const int maxNameLength = 200;
  static const int maxBarcodeLength = 100;
  
  // Default Values
  static const double defaultInitialStock = 0.0;
  static const int defaultRetryAttempts = 3;
  static const Duration defaultRetryDelay = Duration(seconds: 2);
  static const Duration defaultTimeout = Duration(seconds: 30);
  
  // Database Constraints
  static const int maxStringLength = 255;
  static const int maxTextLength = 65535;
  
  // Sync Settings
  static const int maxSyncRetries = 5;
  static const Duration syncRetryDelay = Duration(seconds: 5);
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const int defaultDebounceMs = 300;
  
  // Stock Movement Types
  static const String stockMovementIn = 'in';
  static const String stockMovementOut = 'out';
  static const String stockMovementAdjustment = 'adjustment';
  
  // Transaction Status
  static const String transactionStatusPending = 'pending';
  static const String transactionStatusCompleted = 'completed';
  static const String transactionStatusCancelled = 'cancelled';
  
  // Sync Status
  static const String syncStatusPending = 'pending';
  static const String syncStatusSynced = 'synced';
  static const String syncStatusFailed = 'failed';
  
  // User Roles
  static const String userRoleOwner = 'owner';
  static const String userRoleStaff = 'staff';
}

