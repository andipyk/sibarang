import 'package:flutter/material.dart';
import '../../../core/models/product.dart';
import '../../../core/theme/app_theme.dart';
import 'price_display.dart';

class ProductListItem extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final String? priceText;
  final String? stockText;

  const ProductListItem({
    super.key,
    required this.product,
    this.onTap,
    this.priceText,
    this.stockText,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        product.name,
        style: AppTextStyles.bodyLarge.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.category != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              product.category!,
              style: AppTextStyles.bodySmall,
            ),
          ],
          if (priceText != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              priceText!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (stockText != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              stockText!,
              style: AppTextStyles.bodySmall,
            ),
          ],
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

