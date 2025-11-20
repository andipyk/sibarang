import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../common/app_card.dart';

class CartItemCard extends StatelessWidget {
  final String productName;
  final String unitName;
  final double quantity;
  final double pricePerUnit;
  final double totalPrice;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool canEditPrice;

  const CartItemCard({
    super.key,
    required this.productName,
    required this.unitName,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalPrice,
    this.onEdit,
    this.onDelete,
    this.canEditPrice = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$quantity $unitName × ${CurrencyFormatter.format(pricePerUnit)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  CurrencyFormatter.format(totalPrice),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canEditPrice && onEdit != null)
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: onEdit,
                  tooltip: 'Edit Harga',
                ),
              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: onDelete,
                  color: AppColors.error,
                  tooltip: 'Hapus',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

