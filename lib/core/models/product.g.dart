// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  id: json['id'] as String,
  name: json['name'] as String,
  sku: json['sku'] as String?,
  barcode: json['barcode'] as String?,
  category: json['category'] as String?,
  baseUnit: json['baseUnit'] as String,
  initialStock: (json['initialStock'] as num).toDouble(),
  allowDecimal: json['allowDecimal'] as bool,
  trackExpiry: json['trackExpiry'] as bool,
  trackBatch: json['trackBatch'] as bool,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'sku': instance.sku,
  'barcode': instance.barcode,
  'category': instance.category,
  'baseUnit': instance.baseUnit,
  'initialStock': instance.initialStock,
  'allowDecimal': instance.allowDecimal,
  'trackExpiry': instance.trackExpiry,
  'trackBatch': instance.trackBatch,
  'createdAt': instance.createdAt?.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
};

_ProductUnit _$ProductUnitFromJson(Map<String, dynamic> json) => _ProductUnit(
  id: json['id'] as String,
  productId: json['productId'] as String,
  name: json['name'] as String,
  conversionFactor: (json['conversionFactor'] as num).toDouble(),
);

Map<String, dynamic> _$ProductUnitToJson(_ProductUnit instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'name': instance.name,
      'conversionFactor': instance.conversionFactor,
    };

_ProductPrice _$ProductPriceFromJson(Map<String, dynamic> json) =>
    _ProductPrice(
      id: json['id'] as String,
      productId: json['productId'] as String,
      unitName: json['unitName'] as String,
      price: (json['price'] as num).toDouble(),
    );

Map<String, dynamic> _$ProductPriceToJson(_ProductPrice instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'unitName': instance.unitName,
      'price': instance.price,
    };
