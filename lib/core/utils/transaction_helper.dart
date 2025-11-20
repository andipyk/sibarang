import '../database/app_database.dart';
import '../errors/app_exceptions.dart';
import 'logger.dart';

/// Helper class for database transaction management.
/// 
/// Provides utilities to execute database operations within transactions,
/// ensuring atomicity and proper rollback on errors.
/// 
/// Usage:
/// ```dart
/// await TransactionHelper.executeInTransaction(
///   database,
///   () async {
///     await insertProduct(product);
///     await insertUnits(units);
///   },
/// );
/// ```
class TransactionHelper {
  /// Execute database operations within a transaction
  /// 
  /// If any operation fails, all changes are rolled back
  /// Throws [DatabaseException] if transaction fails
  static Future<T> executeInTransaction<T>(
    AppDatabase database,
    Future<T> Function() action, {
    String? tag,
  }) async {
    try {
      logger.debug('Starting database transaction', tag: tag ?? 'TRANSACTION');
      
      return await database.transaction(() async {
        try {
          final result = await action();
          logger.debug('Database transaction completed successfully', tag: tag ?? 'TRANSACTION');
          return result;
        } catch (e, stackTrace) {
          logger.error('Error in database transaction: $e', 
              tag: tag ?? 'TRANSACTION', stackTrace: stackTrace);
          // Transaction will automatically rollback
          rethrow;
        }
      });
    } catch (e, stackTrace) {
      logger.error('Database transaction failed: $e', 
          tag: tag ?? 'TRANSACTION', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }
  
  /// Execute multiple database operations in a transaction
  /// 
  /// All operations must succeed, otherwise all are rolled back
  static Future<void> executeBatch(
    AppDatabase database,
    List<Future<void> Function()> operations, {
    String? tag,
  }) async {
    await executeInTransaction(
      database,
      () async {
        for (final operation in operations) {
          await operation();
        }
      },
      tag: tag,
    );
  }
}

