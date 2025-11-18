import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/transaction.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/datasources/local/local_transaction_datasource.dart';
import '../../data/datasources/remote/mock_api_client.dart';
import '../../core/database/app_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../providers/auth_provider.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    LocalTransactionDatasource(ref.read(appDatabaseProvider)),
    ref.read(mockApiClientProvider),
    ref.read(connectivityProvider),
  );
});

// Cart state for POS
class CartItem {
  final String productId;
  final String productName;
  final String unitName;
  final double quantity;
  final double pricePerUnit;
  final double totalPrice;
  final String? notes;

  CartItem({
    required this.productId,
    required this.productName,
    required this.unitName,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalPrice,
    this.notes,
  });

  CartItem copyWith({
    String? productId,
    String? productName,
    String? unitName,
    double? quantity,
    double? pricePerUnit,
    double? totalPrice,
    String? notes,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unitName: unitName ?? this.unitName,
      quantity: quantity ?? this.quantity,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      totalPrice: totalPrice ?? (quantity ?? this.quantity) * (pricePerUnit ?? this.pricePerUnit),
      notes: notes ?? this.notes,
    );
  }
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(CartItem item) {
    state = [...state, item];
  }

  void updateItem(int index, CartItem item) {
    final newState = List<CartItem>.from(state);
    newState[index] = item;
    state = newState;
  }

  void removeItem(int index) {
    final newState = List<CartItem>.from(state);
    newState.removeAt(index);
    state = newState;
  }

  void clear() {
    state = [];
  }

  double get totalAmount {
    return state.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).fold(0.0, (sum, item) => sum + item.totalPrice);
});

final transactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final repository = ref.read(transactionRepositoryProvider);
  return await repository.getTransactions();
});

final transactionProvider = FutureProvider.family<Transaction?, String>((ref, transactionId) async {
  final repository = ref.read(transactionRepositoryProvider);
  return await repository.getTransactionById(transactionId);
});

final transactionItemsProvider = FutureProvider.family<List<TransactionItem>, String>((ref, transactionId) async {
  final repository = ref.read(transactionRepositoryProvider);
  return await repository.getTransactionItems(transactionId);
});

