import 'app_exceptions.dart';

/// Extension methods for converting exceptions to user-friendly messages
extension AppExceptionExtensions on Exception {
  /// Convert exception to user-friendly message
  String getUserMessage() {
    if (this is AppException) {
      return (this as AppException).message;
    }
    
    // Handle common Dart/Flutter exceptions
    if (toString().contains('SocketException') || 
        toString().contains('TimeoutException') ||
        toString().contains('NetworkException')) {
      return 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
    }
    
    if (toString().contains('FormatException')) {
      return 'Format data tidak valid.';
    }
    
    // Generic error message
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
  
  /// Check if exception is a network error
  bool isNetworkError() {
    return this is NetworkException ||
           toString().contains('SocketException') ||
           toString().contains('TimeoutException');
  }
  
  /// Check if exception is a database error
  bool isDatabaseError() {
    return this is DatabaseException;
  }
  
  /// Check if exception is a validation error
  bool isValidationError() {
    return this is ValidationException;
  }
  
  /// Check if exception is an authentication error
  bool isAuthenticationError() {
    return this is AuthenticationException;
  }
}

/// Extension for dynamic error types
extension DynamicErrorExtensions on dynamic {
  /// Convert any error to AppException
  AppException toAppException([StackTrace? stackTrace]) {
    if (this is AppException) {
      return this as AppException;
    }
    
    if (this is Exception) {
      final exception = this as Exception;
      final errorStr = exception.toString();
      
      if (errorStr.contains('SocketException') ||
          errorStr.contains('TimeoutException')) {
        return NetworkException.fromError(this, stackTrace);
      }
      
      if (errorStr.contains('DriftException') ||
          errorStr.contains('DatabaseException')) {
        return DatabaseException.fromError(this, stackTrace);
      }
    }
    
    // Generic exception - create a concrete implementation
    return _GenericAppException(
      message: 'Terjadi kesalahan. Silakan coba lagi.',
      code: 'UNKNOWN_ERROR',
      originalError: this,
      stackTrace: stackTrace,
    );
  }
}

/// Internal concrete implementation for generic exceptions
class _GenericAppException extends AppException {
  const _GenericAppException({
    required super.message,
    required super.code,
    super.originalError,
    super.stackTrace,
  });
}

