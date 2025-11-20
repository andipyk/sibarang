import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';

class TransactionSummary extends StatelessWidget {
  final double totalAmount;
  final int itemCount;
  final Color? backgroundColor;
  final Color? textColor;

  const TransactionSummary({
    super.key,
    required this.totalAmount,
    required this.itemCount,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.lg),
          topRight: Radius.circular(AppRadius.lg),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: textColor ?? AppColors.textOnPrimary,
                ),
              ),
              if (itemCount > 0)
                Text(
                  '$itemCount item',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: textColor ?? AppColors.textOnPrimary,
                  ),
                ),
            ],
          ),
          Text(
            CurrencyFormatter.format(totalAmount),
            style: AppTextStyles.h4.copyWith(
              color: textColor ?? AppColors.textOnPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

