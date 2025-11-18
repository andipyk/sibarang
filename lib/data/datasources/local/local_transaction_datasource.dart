import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart' hide Transaction, TransactionItem;
import '../../../core/models/transaction.dart';

class LocalTransactionDatasource {
  final AppDatabase _db;

  LocalTransactionDatasource(this._db);

  Future<String> insertTransaction(Transaction transaction) async {
    await _db.into(_db.transactions).insert(TransactionsCompanion(
      id: Value(transaction.id),
      userId: Value(transaction.userId),
      transactionDate: Value(transaction.transactionDate),
      status: Value(transaction.status.name),
      totalAmount: Value(transaction.totalAmount),
      syncStatus: Value(transaction.syncStatus.name),
      notes: Value(transaction.notes),
      syncedAt: Value(transaction.syncedAt),
      createdAt: Value(transaction.createdAt ?? DateTime.now()),
    ));
    return transaction.id;
  }

  Future<void> insertTransactionItem(TransactionItem item) async {
    await _db.into(_db.transactionItems).insert(TransactionItemsCompanion(
      id: Value(item.id),
      transactionId: Value(item.transactionId),
      productId: Value(item.productId),
      productName: Value(item.productName),
      unitName: Value(item.unitName),
      quantity: Value(item.quantity),
      pricePerUnit: Value(item.pricePerUnit),
      totalPrice: Value(item.totalPrice),
      notes: Value(item.notes),
    ));
  }

  Future<List<Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) async {
    var query = _db.select(_db.transactions);
    
    if (startDate != null) {
      query = query..where((t) => t.transactionDate.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      query = query..where((t) => t.transactionDate.isSmallerOrEqualValue(endDate));
    }
    if (userId != null) {
      query = query..where((t) => t.userId.equals(userId));
    }
    
    final transactions = await (query..orderBy([(t) => OrderingTerm.desc(t.transactionDate)])).get();
    
    return transactions.map((t) => Transaction(
          id: t.id,
          userId: t.userId,
          transactionDate: t.transactionDate,
          status: TransactionStatus.values.firstWhere(
            (s) => s.name == t.status,
            orElse: () => TransactionStatus.pending,
          ),
          totalAmount: t.totalAmount,
          syncStatus: SyncStatus.values.firstWhere(
            (s) => s.name == t.syncStatus,
            orElse: () => SyncStatus.pending,
          ),
          notes: t.notes,
          syncedAt: t.syncedAt,
          createdAt: t.createdAt,
        )).toList();
  }

  Future<Transaction?> getTransactionById(String id) async {
    final transaction = await (_db.select(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    
    if (transaction == null) return null;
    
    return Transaction(
      id: transaction.id,
      userId: transaction.userId,
      transactionDate: transaction.transactionDate,
      status: TransactionStatus.values.firstWhere(
        (s) => s.name == transaction.status,
        orElse: () => TransactionStatus.pending,
      ),
      totalAmount: transaction.totalAmount,
      syncStatus: SyncStatus.values.firstWhere(
        (s) => s.name == transaction.syncStatus,
        orElse: () => SyncStatus.pending,
      ),
      notes: transaction.notes,
      syncedAt: transaction.syncedAt,
      createdAt: transaction.createdAt,
    );
  }

  Future<List<TransactionItem>> getTransactionItems(String transactionId) async {
    final items = await (_db.select(_db.transactionItems)
          ..where((i) => i.transactionId.equals(transactionId)))
        .get();
    
    return items.map((i) => TransactionItem(
          id: i.id,
          transactionId: i.transactionId,
          productId: i.productId,
          productName: i.productName,
          unitName: i.unitName,
          quantity: i.quantity,
          pricePerUnit: i.pricePerUnit,
          totalPrice: i.totalPrice,
          notes: i.notes,
        )).toList();
  }

  Future<List<Transaction>> getPendingSyncTransactions() async {
    final transactions = await (_db.select(_db.transactions)
          ..where((t) => t.syncStatus.equals('pending')))
        .get();
    
    return transactions.map((t) => Transaction(
          id: t.id,
          userId: t.userId,
          transactionDate: t.transactionDate,
          status: TransactionStatus.values.firstWhere(
            (s) => s.name == t.status,
            orElse: () => TransactionStatus.pending,
          ),
          totalAmount: t.totalAmount,
          syncStatus: SyncStatus.pending,
          notes: t.notes,
          syncedAt: t.syncedAt,
          createdAt: t.createdAt,
        )).toList();
  }

  Future<void> updateSyncStatus(String transactionId, SyncStatus status) async {
    await (_db.update(_db.transactions)..where((t) => t.id.equals(transactionId)))
        .write(TransactionsCompanion(
      syncStatus: Value(status.name),
      syncedAt: Value(status == SyncStatus.synced ? DateTime.now() : null),
    ));
  }
}

