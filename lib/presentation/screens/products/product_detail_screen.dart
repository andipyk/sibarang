import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/product_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/product/price_display.dart';
import '../../../core/utils/currency_formatter.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends ConsumerWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productProvider(productId));
    final stockAsync = ref.watch(productStockProvider(productId));
    final pricesAsync = ref.watch(productPricesProvider(productId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              productAsync.whenData((product) {
                if (product != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductFormScreen(product: product),
                    ),
                  );
                }
              });
            },
          ),
        ],
      ),
      body: productAsync.when(
        data: (product) {
          if (product == null) {
            return const Center(child: Text('Barang tidak ditemukan'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: AppTextStyles.h3,
                      ),
                      if (product.category != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Kategori: ${product.category}',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                      if (product.sku != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'SKU: ${product.sku}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                      if (product.barcode != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Barcode: ${product.barcode}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stok',
                        style: AppTextStyles.h5,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      stockAsync.when(
                        data: (stock) => Text(
                          '$stock ${product.baseUnit}',
                          style: AppTextStyles.h4.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        loading: () => const LoadingIndicator(),
                        error: (_, __) => Text(
                          'Error',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Satuan Dasar: ${product.baseUnit}',
                        style: AppTextStyles.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Izinkan Desimal: ${product.allowDecimal ? "Ya" : "Tidak"}',
                        style: AppTextStyles.bodyMedium,
                      ),
                      if (product.trackExpiry) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Lacak Expiry: Ya',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                      if (product.trackBatch) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Lacak Batch: Ya',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Harga Jual',
                        style: AppTextStyles.h5,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      pricesAsync.when(
                        data: (prices) {
                          if (prices.isEmpty) {
                            return Text(
                              'Belum ada harga',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            );
                          }
                          return Column(
                            children: prices.map((price) {
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  price.unitName,
                                  style: AppTextStyles.bodyMedium,
                                ),
                                trailing: PriceDisplay(
                                  price: price.price,
                                  style: AppTextStyles.bodyMedium,
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const LoadingIndicator(),
                        error: (_, __) => Text(
                          'Error',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, stack) => ErrorState(
          message: error.toString(),
          onRetry: () {
            ref.refresh(productProvider(productId));
          },
        ),
      ),
    );
  }
}

