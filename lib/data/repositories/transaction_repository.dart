import '../../core/models/transaction.dart';
import '../datasources/local/local_transaction_datasource.dart';
import '../datasources/remote/mock_api_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:convert';

class TransactionRepository {
  final LocalTransactionDatasource _localDatasource;
  final MockApiClient _apiClient;
  final Connectivity _connectivity;

  TransactionRepository(
    this._localDatasource,
    this._apiClient,
    this._connectivity,
  );

  Future<Transaction> createTransaction(Transaction transaction) async {
    // Save to local first (offline-first)
    await _localDatasource.insertTransaction(transaction);
    
    // Try to sync to remote if online
    if (await _isOnline()) {
      try {
        final response = await _apiClient.createTransaction(transaction.toJson());
        if (response['success'] == true) {
          final syncedTransaction = Transaction.fromJson(response['data']);
          // Update sync status
          await _localDatasource.updateSyncStatus(
            transaction.id,
            SyncStatus.synced,
          );
          return syncedTransaction;
        }
      } catch (e) {
        // If sync fails, transaction stays in local with pending status
      }
    }
    
    return transaction;
  }

  Future<void> addTransactionItem(TransactionItem item) async {
    await _localDatasource.insertTransactionItem(item);
  }

  Future<List<Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) async {
    return await _localDatasource.getTransactions(
      startDate: startDate,
      endDate: endDate,
      userId: userId,
    );
  }

  Future<Transaction?> getTransactionById(String id) async {
    return await _localDatasource.getTransactionById(id);
  }

  Future<List<TransactionItem>> getTransactionItems(String transactionId) async {
    return await _localDatasource.getTransactionItems(transactionId);
  }

  Future<List<Transaction>> getPendingSyncTransactions() async {
    return await _localDatasource.getPendingSyncTransactions();
  }

  Future<void> syncPendingTransactions() async {
    if (!await _isOnline()) return;

    final pendingTransactions = await getPendingSyncTransactions();
    
    for (final transaction in pendingTransactions) {
      try {
        final items = await getTransactionItems(transaction.id);
        final transactionData = {
          ...transaction.toJson(),
          'items': items.map((i) => i.toJson()).toList(),
        };
        
        final response = await _apiClient.createTransaction(transactionData);
        
        if (response['success'] == true) {
          await _localDatasource.updateSyncStatus(
            transaction.id,
            SyncStatus.synced,
          );
        }
      } catch (e) {
        // Mark as failed or keep as pending for retry
        await _localDatasource.updateSyncStatus(
          transaction.id,
          SyncStatus.failed,
        );
      }
    }
  }

  Future<bool> _isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
}

