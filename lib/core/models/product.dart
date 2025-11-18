import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    String? sku,
    String? barcode,
    String? category,
    required String baseUnit, // Satuan dasar (Pcs, Meter, Gram)
    required double initialStock, // Stok awal dalam satuan dasar
    required bool allowDecimal, // Izinkan kuantitas desimal
    required bool trackExpiry, // Lacak tanggal kadaluwarsa
    required bool trackBatch, // Lacak nomor batch
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}

@freezed
abstract class ProductUnit with _$ProductUnit {
  const factory ProductUnit({
    required String id,
    required String productId,
    required String name, // Nama satuan (Roll, Lusin, dll)
    required double conversionFactor, // 1 Roll = 25 Meter (conversionFactor = 25)
  }) = _ProductUnit;

  factory ProductUnit.fromJson(Map<String, dynamic> json) =>
      _$ProductUnitFromJson(json);
}

@freezed
abstract class ProductPrice with _$ProductPrice {
  const factory ProductPrice({
    required String id,
    required String productId,
    required String unitName, // Nama satuan (Meter, Roll, dll)
    required double price, // Harga jual
  }) = _ProductPrice;

  factory ProductPrice.fromJson(Map<String, dynamic> json) =>
      _$ProductPriceFromJson(json);
}

