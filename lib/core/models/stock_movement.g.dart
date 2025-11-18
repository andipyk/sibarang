// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_movement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StockMovement _$StockMovementFromJson(Map<String, dynamic> json) =>
    _StockMovement(
      id: json['id'] as String,
      productId: json['productId'] as String,
      type: $enumDecode(_$MovementTypeEnumMap, json['type']),
      quantity: (json['quantity'] as num).toDouble(),
      unitName: json['unitName'] as String,
      conversionFactor: (json['conversionFactor'] as num).toDouble(),
      referenceId: json['referenceId'] as String?,
      notes: json['notes'] as String?,
      expiryDate: json['expiryDate'] == null
          ? null
          : DateTime.parse(json['expiryDate'] as String),
      batchNumber: json['batchNumber'] as String?,
      movementDate: DateTime.parse(json['movementDate'] as String),
      userId: json['userId'] as String,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$StockMovementToJson(_StockMovement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'type': _$MovementTypeEnumMap[instance.type]!,
      'quantity': instance.quantity,
      'unitName': instance.unitName,
      'conversionFactor': instance.conversionFactor,
      'referenceId': instance.referenceId,
      'notes': instance.notes,
      'expiryDate': instance.expiryDate?.toIso8601String(),
      'batchNumber': instance.batchNumber,
      'movementDate': instance.movementDate.toIso8601String(),
      'userId': instance.userId,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

const _$MovementTypeEnumMap = {
  MovementType.in_: 'in_',
  MovementType.out: 'out',
  MovementType.adjustment: 'adjustment',
};
