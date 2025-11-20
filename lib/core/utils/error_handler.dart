import 'package:flutter/material.dart';
import '../errors/app_exceptions.dart';
import '../errors/error_extensions.dart';
import 'logger.dart';

/// Error handler utility for UI layer.
/// 
/// Provides helper methods to display errors to users in a user-friendly way.
/// Automatically logs errors and converts exceptions to readable messages.
/// 
/// Usage:
/// ```dart
/// ErrorHandler.showErrorSnackBar(context, error);
/// await ErrorHandler.showErrorDialog(context, error, onRetry: () => retry());
/// ```
class ErrorHandler {
  /// Show error in SnackBar
  static void showErrorSnackBar(
    BuildContext context,
    dynamic error, {
    String? customMessage,
    Duration duration = const Duration(seconds: 4),
  }) {
    final message = customMessage ?? _getErrorMessage(error);
    
    // Log error
    if (error is AppException) {
      logger.error(
        'Error: ${error.message}',
        tag: error.code,
        stackTrace: error.stackTrace,
      );
    } else if (error is Exception) {
      logger.logException(error, null, tag: 'UI_ERROR');
    } else {
      logger.error('Error: $error', tag: 'UI_ERROR');
    }
    
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: duration,
        action: SnackBarAction(
          label: 'Tutup',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }
  
  /// Show error in Dialog
  static Future<void> showErrorDialog(
    BuildContext context,
    dynamic error, {
    String? customMessage,
    String? title,
    VoidCallback? onRetry,
  }) async {
    final message = customMessage ?? _getErrorMessage(error);
    final errorTitle = title ?? 'Terjadi Kesalahan';
    
    // Log error
    if (error is AppException) {
      logger.error(
        'Error: ${error.message}',
        tag: error.code,
        stackTrace: error.stackTrace,
      );
    } else if (error is Exception) {
      logger.logException(error, null, tag: 'UI_ERROR');
    } else {
      logger.error('Error: $error', tag: 'UI_ERROR');
    }
    
    if (!context.mounted) return;
    
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(errorTitle),
        content: Text(message),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('Coba Lagi'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  
  /// Handle error and show appropriate UI feedback
  static Future<T?> handleError<T>(
    BuildContext context,
    Future<T> Function() action, {
    String? errorMessage,
    bool showSnackBar = true,
    bool showDialog = false,
    VoidCallback? onRetry,
  }) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      // Log error with stack trace
      logger.logException(error, stackTrace, tag: 'HANDLED_ERROR');
      
      if (!context.mounted) return null;
      
      if (showDialog) {
        await showErrorDialog(
          context,
          error,
          customMessage: errorMessage,
          onRetry: onRetry,
        );
      } else if (showSnackBar) {
        showErrorSnackBar(
          context,
          error,
          customMessage: errorMessage,
        );
      }
      
      return null;
    }
  }
  
  /// Get user-friendly error message
  static String getUserMessage(dynamic error) {
    return _getErrorMessage(error);
  }
  
  /// Internal helper to get error message
  static String _getErrorMessage(dynamic error) {
    if (error is AppException) {
      return error.message;
    }
    
    if (error is Exception) {
      return error.getUserMessage();
    }
    
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
  
  /// Check if error is retryable
  static bool isRetryable(dynamic error) {
    if (error is NetworkException) {
      return true;
    }
    
    if (error is SyncException) {
      return true;
    }
    
    if (error is Exception && error.isNetworkError()) {
      return true;
    }
    
    return false;
  }
}

