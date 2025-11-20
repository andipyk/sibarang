import '../../core/models/transaction.dart';
import '../datasources/local/local_transaction_datasource.dart';
import '../datasources/remote/mock_api_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/utils/logger.dart';
import '../../core/config/app_config.dart';
import 'dart:async';

class TransactionRepository {
  final LocalTransactionDatasource _localDatasource;
  final MockApiClient _apiClient;
  final Connectivity _connectivity;

  TransactionRepository(
    this._localDatasource,
    this._apiClient,
    this._connectivity,
  );

  /// Create new transaction
  /// 
  /// Throws [ValidationException] if transaction data is invalid
  /// Throws [DatabaseException] if database error occurs
  /// Throws [NetworkException] if network error occurs during sync
  Future<Transaction> createTransaction(Transaction transaction) async {
    // Validate transaction
    if (transaction.totalAmount < 0) {
      logger.warning('Transaction validation failed: Total amount cannot be negative', tag: 'TRANSACTION');
      throw ValidationException(
        message: 'Total transaksi tidak boleh negatif',
        field: 'totalAmount',
      );
    }
    
    try {
      logger.info('Creating transaction: ${transaction.id}', tag: 'TRANSACTION');
      
      // Save to local first (offline-first)
      await _localDatasource.insertTransaction(transaction);
      logger.info('Transaction saved to local database: ${transaction.id}', tag: 'TRANSACTION');
      
      // Try to sync to remote if online
      if (await _isOnline()) {
        try {
          logger.debug('Syncing transaction to remote: ${transaction.id}', tag: 'TRANSACTION');
          final response = await _apiClient.createTransaction(transaction.toJson());
          if (response['success'] == true) {
            final syncedTransaction = Transaction.fromJson(response['data'] as Map<String, dynamic>);
            // Update sync status
            await _localDatasource.updateSyncStatus(
              transaction.id,
              SyncStatus.synced,
            );
            logger.info('Transaction synced to remote: ${transaction.id}', tag: 'TRANSACTION');
            return syncedTransaction;
          } else {
            logger.warning('Transaction sync failed: ${response['message']}', tag: 'TRANSACTION');
          }
        } catch (e, stackTrace) {
          logger.warning('Failed to sync transaction to remote: $e', tag: 'TRANSACTION');
          // If sync fails, transaction stays in local with pending status
          // Don't throw error, just log warning
        }
      } else {
        logger.info('Offline mode: Transaction saved locally, will sync when online', tag: 'TRANSACTION');
      }
      
      return transaction;
    } on ValidationException {
      rethrow;
    } catch (e, stackTrace) {
      logger.error('Failed to create transaction: $e', tag: 'TRANSACTION', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Add transaction item
  /// 
  /// Throws [ValidationException] if item data is invalid
  /// Throws [DatabaseException] if database error occurs
  Future<void> addTransactionItem(TransactionItem item) async {
    // Validate item
    if (item.quantity <= 0) {
      logger.warning('Transaction item validation failed: Quantity must be positive', tag: 'TRANSACTION');
      throw ValidationException(
        message: 'Kuantitas harus lebih dari 0',
        field: 'quantity',
      );
    }
    
    if (item.pricePerUnit < 0) {
      logger.warning('Transaction item validation failed: Price cannot be negative', tag: 'TRANSACTION');
      throw ValidationException(
        message: 'Harga tidak boleh negatif',
        field: 'pricePerUnit',
      );
    }
    
    try {
      logger.debug('Adding transaction item: ${item.id}', tag: 'TRANSACTION');
      await _localDatasource.insertTransactionItem(item);
      logger.debug('Transaction item added: ${item.id}', tag: 'TRANSACTION');
    } on ValidationException {
      rethrow;
    } catch (e, stackTrace) {
      logger.error('Failed to add transaction item: $e', tag: 'TRANSACTION', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Get transactions with optional filters
  /// 
  /// Throws [DatabaseException] if database error occurs
  Future<List<Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) async {
    try {
      logger.debug('Fetching transactions', tag: 'TRANSACTION');
      final transactions = await _localDatasource.getTransactions(
        startDate: startDate,
        endDate: endDate,
        userId: userId,
      );
      logger.info('Fetched ${transactions.length} transactions', tag: 'TRANSACTION');
      return transactions;
    } catch (e, stackTrace) {
      logger.error('Failed to get transactions: $e', tag: 'TRANSACTION', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Get transaction by ID
  /// 
  /// Returns null if not found
  /// Throws [DatabaseException] if database error occurs
  Future<Transaction?> getTransactionById(String id) async {
    try {
      logger.debug('Fetching transaction: $id', tag: 'TRANSACTION');
      final transaction = await _localDatasource.getTransactionById(id);
      if (transaction == null) {
        logger.debug('Transaction not found: $id', tag: 'TRANSACTION');
      }
      return transaction;
    } catch (e, stackTrace) {
      logger.error('Failed to get transaction: $e', tag: 'TRANSACTION', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Get transaction items
  /// 
  /// Throws [DatabaseException] if database error occurs
  Future<List<TransactionItem>> getTransactionItems(String transactionId) async {
    try {
      logger.debug('Fetching transaction items: $transactionId', tag: 'TRANSACTION');
      final items = await _localDatasource.getTransactionItems(transactionId);
      logger.debug('Fetched ${items.length} transaction items', tag: 'TRANSACTION');
      return items;
    } catch (e, stackTrace) {
      logger.error('Failed to get transaction items: $e', tag: 'TRANSACTION', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Get pending sync transactions
  /// 
  /// Throws [DatabaseException] if database error occurs
  Future<List<Transaction>> getPendingSyncTransactions() async {
    try {
      logger.debug('Fetching pending sync transactions', tag: 'TRANSACTION');
      final transactions = await _localDatasource.getPendingSyncTransactions();
      logger.debug('Found ${transactions.length} pending transactions', tag: 'TRANSACTION');
      return transactions;
    } catch (e, stackTrace) {
      logger.error('Failed to get pending sync transactions: $e', tag: 'TRANSACTION', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Sync pending transactions to remote
  /// 
  /// Uses retry logic with exponential backoff
  /// Throws [SyncException] if sync fails after all retries
  Future<void> syncPendingTransactions() async {
    if (!await _isOnline()) {
      logger.debug('Offline: Skipping sync', tag: 'TRANSACTION');
      return;
    }

    logger.info('Starting sync of pending transactions', tag: 'TRANSACTION');
    final pendingTransactions = await getPendingSyncTransactions();
    
    if (pendingTransactions.isEmpty) {
      logger.debug('No pending transactions to sync', tag: 'TRANSACTION');
      return;
    }
    
    logger.info('Found ${pendingTransactions.length} pending transactions', tag: 'TRANSACTION');
    
    int successCount = 0;
    int failCount = 0;
    
    for (final transaction in pendingTransactions) {
      bool synced = false;
      
      // Retry logic
      for (int attempt = 1; attempt <= AppConfig.maxRetryAttempts; attempt++) {
        try {
          logger.debug('Syncing transaction ${transaction.id} (attempt $attempt)', tag: 'TRANSACTION');
          
          final items = await getTransactionItems(transaction.id);
          final transactionData = <String, dynamic>{
            ...transaction.toJson(),
            'items': items.map((i) => i.toJson()).toList(),
          };
          
          final response = await _apiClient.createTransaction(transactionData);
          
          if (response['success'] == true) {
            await _localDatasource.updateSyncStatus(
              transaction.id,
              SyncStatus.synced,
            );
            logger.info('Transaction synced successfully: ${transaction.id}', tag: 'TRANSACTION');
            synced = true;
            successCount++;
            break; // Success, exit retry loop
          } else {
            logger.warning('Transaction sync failed: ${response['message']}', tag: 'TRANSACTION');
          }
        } catch (e, stackTrace) {
          logger.warning('Transaction sync attempt $attempt failed: $e', tag: 'TRANSACTION');
          
          // If not the last attempt, wait before retrying
          if (attempt < AppConfig.maxRetryAttempts) {
            await Future<void>.delayed(AppConfig.retryDelay * attempt); // Exponential backoff
          } else {
            // Last attempt failed, mark as failed
            logger.error('Transaction sync failed after ${AppConfig.maxRetryAttempts} attempts: ${transaction.id}', 
                tag: 'TRANSACTION', stackTrace: stackTrace);
            await _localDatasource.updateSyncStatus(
              transaction.id,
              SyncStatus.failed,
            );
            failCount++;
          }
        }
      }
    }
    
    logger.info('Sync completed: $successCount succeeded, $failCount failed', tag: 'TRANSACTION');
    
    if (failCount > 0 && successCount == 0) {
      // All transactions failed to sync
      throw SyncException.failed('$failCount transaksi gagal disinkronkan');
    }
  }

  Future<bool> _isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
}

