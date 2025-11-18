import 'package:connectivity_plus/connectivity_plus.dart';
import '../data/repositories/transaction_repository.dart';
import '../data/repositories/product_repository.dart';

class SyncService {
  final TransactionRepository _transactionRepository;
  final ProductRepository _productRepository;
  final Connectivity _connectivity;

  SyncService(
    this._transactionRepository,
    this._productRepository,
    this._connectivity,
  );

  Future<void> syncAll() async {
    if (!await _isOnline()) return;

    // Sync pending transactions
    await _transactionRepository.syncPendingTransactions();
    
    // Sync products (if needed)
    // For now, products are synced on-demand
  }

  Future<bool> _isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Stream<bool> connectivityStream() {
    return _connectivity.onConnectivityChanged.map((result) {
      return result != ConnectivityResult.none;
    });
  }
}

