import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';

class PriceDisplay extends StatelessWidget {
  final double price;
  final String? unitName;
  final bool isCompact;
  final TextStyle? style;

  const PriceDisplay({
    super.key,
    required this.price,
    this.unitName,
    this.isCompact = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final formattedPrice = isCompact
        ? CurrencyFormatter.formatCompact(price)
        : CurrencyFormatter.format(price);

    final displayText = unitName != null
        ? '$formattedPrice / $unitName'
        : formattedPrice;

    return Text(
      displayText,
      style: style ?? AppTextStyles.bodyMedium.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}

