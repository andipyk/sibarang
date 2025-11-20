/// Application configuration
class AppConfig {
  // App Info
  static const String appName = 'Sibarang';
  static const String appVersion = '1.0.0';
  
  // Database
  static const String databaseName = 'sibarang.db';
  static const int databaseVersion = 1;
  
  // Error Messages
  static const String errorNetwork = 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
  static const String errorDatabase = 'Terjadi kesalahan pada database.';
  static const String errorValidation = 'Data yang dimasukkan tidak valid.';
  static const String errorAuth = 'Email atau password salah.';
  static const String errorNotFound = 'Data tidak ditemukan.';
  static const String errorSync = 'Gagal melakukan sinkronisasi.';
  static const String errorGeneric = 'Terjadi kesalahan. Silakan coba lagi.';
  
  // Validation Messages
  static const String validationRequired = 'Field ini wajib diisi';
  static const String validationEmail = 'Format email tidak valid';
  static const String validationPassword = 'Password minimal 6 karakter';
  static const String validationNumber = 'Harus berupa angka';
  static const String validationPositive = 'Harus lebih dari 0';
  static const String validationPrice = 'Harga tidak valid';
  static const String validationQuantity = 'Kuantitas tidak valid';
  
  // Database Constraints
  static const int maxStringLength = 255;
  static const int maxTextLength = 65535;
  static const double minPrice = 0.0;
  static const double minQuantity = 0.0;
  
  // Retry Settings
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  static const Duration requestTimeout = Duration(seconds: 30);
}

