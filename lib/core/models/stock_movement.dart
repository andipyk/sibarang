import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock_movement.freezed.dart';
part 'stock_movement.g.dart';

enum MovementType {
  in_, // Stok masuk
  out, // Stok keluar
  adjustment, // Penyesuaian stok
}

@freezed
abstract class StockMovement with _$StockMovement {
  const factory StockMovement({
    required String id,
    required String productId,
    required MovementType type,
    required double quantity, // Dalam satuan dasar
    required String unitName, // Satuan yang digunakan saat input
    required double conversionFactor, // Faktor konversi ke satuan dasar
    String? referenceId, // ID transaksi atau pembelian
    String? notes,
    DateTime? expiryDate, // Jika trackExpiry = true
    String? batchNumber, // Jika trackBatch = true
    required DateTime movementDate,
    required String userId,
    DateTime? createdAt,
  }) = _StockMovement;

  factory StockMovement.fromJson(Map<String, dynamic> json) =>
      _$StockMovementFromJson(json);
}

