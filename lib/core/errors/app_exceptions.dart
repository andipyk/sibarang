/// Base exception class for all app exceptions.
/// 
/// All custom exceptions in the app should extend this class.
/// Provides user-friendly messages and error codes for logging.
abstract class AppException implements Exception {
  /// User-friendly error message
  final String message;
  
  /// Error code for logging and debugging
  final String code;
  
  /// Original error/exception for debugging
  final dynamic originalError;
  
  /// Stack trace if available
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    required this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

/// Network-related exceptions
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.originalError,
    super.stackTrace,
  }) : super(code: 'NETWORK_ERROR');

  factory NetworkException.fromError(dynamic error, StackTrace? stackTrace) {
    return NetworkException(
      message: 'Gagal terhubung ke server. Periksa koneksi internet Anda.',
      originalError: error,
      stackTrace: stackTrace,
    );
  }
}

/// Database-related exceptions
class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.originalError,
    super.stackTrace,
  }) : super(code: 'DATABASE_ERROR');

  factory DatabaseException.fromError(dynamic error, StackTrace? stackTrace) {
    String message = 'Terjadi kesalahan pada database.';
    
    if (error.toString().contains('UNIQUE constraint')) {
      message = 'Data sudah ada di database.';
    } else if (error.toString().contains('NOT NULL constraint')) {
      message = 'Data yang diperlukan tidak lengkap.';
    } else if (error.toString().contains('FOREIGN KEY constraint')) {
      message = 'Data yang direferensikan tidak ditemukan.';
    }
    
    return DatabaseException(
      message: message,
      originalError: error,
      stackTrace: stackTrace,
    );
  }
}

/// Validation-related exceptions
class ValidationException extends AppException {
  final String? field;

  const ValidationException({
    required super.message,
    this.field,
    super.originalError,
    super.stackTrace,
  }) : super(code: 'VALIDATION_ERROR');
}

/// Authentication-related exceptions
class AuthenticationException extends AppException {
  const AuthenticationException({
    required super.message,
    super.originalError,
    super.stackTrace,
  }) : super(code: 'AUTH_ERROR');

  factory AuthenticationException.invalidCredentials() {
    return const AuthenticationException(
      message: 'Email atau password salah.',
    );
  }

  factory AuthenticationException.unauthorized() {
    return const AuthenticationException(
      message: 'Anda tidak memiliki izin untuk melakukan aksi ini.',
    );
  }

  factory AuthenticationException.sessionExpired() {
    return const AuthenticationException(
      message: 'Sesi Anda telah berakhir. Silakan login kembali.',
    );
  }
}

/// Resource not found exceptions
class NotFoundException extends AppException {
  final String? resourceType;
  final String? resourceId;

  const NotFoundException({
    required super.message,
    this.resourceType,
    this.resourceId,
    super.originalError,
    super.stackTrace,
  }) : super(code: 'NOT_FOUND');

  factory NotFoundException.resource(String resourceType, String? resourceId) {
    return NotFoundException(
      message: '$resourceType tidak ditemukan.',
      resourceType: resourceType,
      resourceId: resourceId,
    );
  }
}

/// Sync-related exceptions
class SyncException extends AppException {
  const SyncException({
    required super.message,
    super.originalError,
    super.stackTrace,
  }) : super(code: 'SYNC_ERROR');

  factory SyncException.failed(String details) {
    return SyncException(
      message: 'Gagal melakukan sinkronisasi: $details',
    );
  }

  factory SyncException.offline() {
    return const SyncException(
      message: 'Tidak ada koneksi internet. Data akan disinkronkan saat online.',
    );
  }
}

