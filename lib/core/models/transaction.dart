import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

enum TransactionStatus {
  pending, // Belum dibayar
  completed, // Sudah dibayar
  cancelled, // Dibatalkan
}

enum SyncStatus {
  synced, // Sudah di-sync ke server
  pending, // Menunggu sync
  failed, // Gagal sync
}

@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String userId,
    required DateTime transactionDate,
    required TransactionStatus status,
    required double totalAmount,
    required SyncStatus syncStatus,
    String? notes,
    DateTime? syncedAt,
    DateTime? createdAt,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}

@freezed
abstract class TransactionItem with _$TransactionItem {
  const factory TransactionItem({
    required String id,
    required String transactionId,
    required String productId,
    required String productName,
    required String unitName, // Satuan yang digunakan (Meter, Roll, dll)
    required double quantity, // Kuantitas dalam satuan yang dipilih
    required double pricePerUnit, // Harga per satuan (bisa diubah staff)
    required double totalPrice, // quantity * pricePerUnit
    String? notes,
  }) = _TransactionItem;

  factory TransactionItem.fromJson(Map<String, dynamic> json) =>
      _$TransactionItemFromJson(json);
}

