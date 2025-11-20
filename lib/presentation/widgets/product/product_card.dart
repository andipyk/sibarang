import 'package:flutter/material.dart';
import '../../../core/models/product.dart';
import '../../../core/theme/app_theme.dart';
import '../common/app_card.dart';
import 'price_display.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final String? priceText;
  final String? stockText;
  final Widget? trailing;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.priceText,
    this.stockText,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: AppTextStyles.h5,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (product.category != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              product.category!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (priceText != null || stockText != null) ...[
            const SizedBox(height: AppSpacing.sm),
            if (priceText != null)
              Text(
                priceText!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (stockText != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Icon(
                    Icons.inventory_2,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    stockText!,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

