import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/user.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../widgets/sync_status_indicator.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/transaction/cart_item_card.dart';
import '../../widgets/transaction/transaction_summary.dart';
import '../../widgets/product/product_list_item.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/models/transaction.dart';
import '../../../core/models/product.dart';
import 'dart:math';

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  final _searchController = TextEditingController();
  MobileScannerController? _scannerController;

  @override
  void dispose() {
    _searchController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  void _scanBarcode() {
    setState(() {
      _scannerController = MobileScannerController();
    });
  }

  void _addProductToCart(String productId) async {
    final product = await ref.read(productRepositoryProvider).getProductById(productId);
    if (product == null) return;

    final prices = await ref.read(productRepositoryProvider).getProductPrices(productId);
    final units = await ref.read(productRepositoryProvider).getProductUnits(productId);

    // Show unit selection dialog
    final selectedUnit = await showDialog<String>(
      context: context,
      builder: (context) => AppDialog(
        title: 'Pilih Satuan',
        content: _UnitSelectionDialog(
          baseUnit: product.baseUnit,
          units: units,
          prices: prices,
        ),
      ),
    );

    if (selectedUnit == null) return;

    final selectedPrice = prices.firstWhere(
      (p) => p.unitName == selectedUnit,
      orElse: () => prices.first,
    );

    // Show quantity input
    final quantity = await showDialog<double>(
      context: context,
      builder: (context) => _QuantityInputDialog(
        product: product,
        unitName: selectedUnit,
      ),
    );

    if (quantity == null || quantity <= 0) return;

    final cartItem = CartItem(
      productId: product.id,
      productName: product.name,
      unitName: selectedUnit,
      quantity: quantity,
      pricePerUnit: selectedPrice.price,
      totalPrice: quantity * selectedPrice.price,
    );

    ref.read(cartProvider.notifier).addItem(cartItem);
  }

  void _editPrice(int index, CartItem item) async {
    final user = ref.read(authStateProvider).value;
    final isOwner = user?.role == UserRole.owner;
    
    // TODO: Check staff permission for edit price
    if (!isOwner) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda tidak memiliki izin untuk mengubah harga')),
      );
      return;
    }

    final priceController = TextEditingController(
      text: item.pricePerUnit.toStringAsFixed(0),
    );

    final newPrice = await showDialog<double>(
      context: context,
      builder: (context) => AppDialog(
        title: 'Edit Harga',
        content: AppTextField(
          controller: priceController,
          labelText: 'Harga per ${item.unitName}',
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final price = double.tryParse(priceController.text);
              if (price != null && price > 0) {
                Navigator.pop(context, price);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newPrice != null && newPrice > 0) {
      final updatedItem = item.copyWith(
        pricePerUnit: newPrice,
        totalPrice: item.quantity * newPrice,
      );
      ref.read(cartProvider.notifier).updateItem(index, updatedItem);
    }
  }

  Future<void> _checkout() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang kosong')),
      );
      return;
    }

    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final transactionId = 'trans_${Random().nextInt(100000)}';
    final totalAmount = ref.read(cartTotalProvider);

    final transaction = Transaction(
      id: transactionId,
      userId: user.id,
      transactionDate: DateTime.now(),
      status: TransactionStatus.completed,
      totalAmount: totalAmount,
      syncStatus: SyncStatus.pending,
      createdAt: DateTime.now(),
    );

    final repository = ref.read(transactionRepositoryProvider);
    await repository.createTransaction(transaction);

    for (final item in cart) {
      final transactionItem = TransactionItem(
        id: 'item_${Random().nextInt(100000)}',
        transactionId: transactionId,
        productId: item.productId,
        productName: item.productName,
        unitName: item.unitName,
        quantity: item.quantity,
        pricePerUnit: item.pricePerUnit,
        totalPrice: item.totalPrice,
      );
      await repository.addTransactionItem(transactionItem);
    }

    ref.read(cartProvider.notifier).clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final productsAsync = ref.watch(filteredProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir/POS'),
        actions: const [
          SyncStatusIndicator(),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Cart Section
          Expanded(
            flex: 2,
            child: Container(
              color: AppColors.surfaceVariant,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Keranjang',
                          style: AppTextStyles.h5,
                        ),
                        Text(
                          '${cart.length} item',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: cart.isEmpty
                        ? const EmptyState(
                            icon: Icons.shopping_cart_outlined,
                            title: 'Keranjang kosong',
                            message: 'Tambahkan barang ke keranjang untuk memulai transaksi',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                            itemCount: cart.length,
                            itemBuilder: (context, index) {
                              final item = cart[index];
                              final user = ref.read(authStateProvider).value;
                              final canEditPrice = user?.role == UserRole.owner;
                              
                              return CartItemCard(
                                productName: item.productName,
                                unitName: item.unitName,
                                quantity: item.quantity,
                                pricePerUnit: item.pricePerUnit,
                                totalPrice: item.totalPrice,
                                canEditPrice: canEditPrice,
                                onEdit: () => _editPrice(index, item),
                                onDelete: () {
                                  ref.read(cartProvider.notifier).removeItem(index);
                                },
                              );
                            },
                          ),
                  ),
                  TransactionSummary(
                    totalAmount: total,
                    itemCount: cart.length,
                  ),
                ],
              ),
            ),
          ),
          // Search Section
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _searchController,
                        hintText: 'Cari barang atau scan barcode...',
                        prefixIcon: Icons.search,
                        onChanged: (value) {
                          ref.read(productSearchProvider.notifier).state = value;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: _scanBarcode,
                      tooltip: 'Scan Barcode',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: productsAsync.when(
                    data: (products) {
                      if (products.isEmpty) {
                        return const EmptyState(
                          icon: Icons.inventory_2,
                          title: 'Tidak ada barang',
                          message: 'Coba cari dengan kata kunci lain',
                        );
                      }
                      return ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductListItem(
                            product: product,
                            onTap: () => _addProductToCart(product.id),
                          );
                        },
                      );
                    },
                    loading: () => const Center(
                      child: LoadingIndicator(),
                    ),
                    error: (error, stack) => ErrorState(
                      message: error.toString(),
                      onRetry: () {
                        ref.refresh(filteredProductsProvider);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: cart.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _checkout,
              backgroundColor: AppColors.success,
              label: const Text('Bayar'),
              icon: const Icon(Icons.payment),
            ),
    );
  }
}

class _UnitSelectionDialog extends StatelessWidget {
  final String baseUnit;
  final List<ProductUnit> units;
  final List<ProductPrice> prices;

  const _UnitSelectionDialog({
    required this.baseUnit,
    required this.units,
    required this.prices,
  });

  @override
  Widget build(BuildContext context) {
    final allUnits = [
      baseUnit,
      ...units.map((u) => u.name),
    ];

    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: allUnits.map((unitName) {
          final price = prices.firstWhere(
            (p) => p.unitName == unitName,
            orElse: () => prices.first,
          );
          return ListTile(
            title: Text(unitName),
            subtitle: Text(CurrencyFormatter.format(price.price)),
            onTap: () {
              Navigator.pop(context, unitName);
            },
          );
        }).toList(),
      ),
    );
  }
}

class _QuantityInputDialog extends StatefulWidget {
  final Product product;
  final String unitName;

  const _QuantityInputDialog({
    required this.product,
    required this.unitName,
  });

  @override
  State<_QuantityInputDialog> createState() => _QuantityInputDialogState();
}

class _QuantityInputDialogState extends State<_QuantityInputDialog> {
  final _quantityController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: 'Jumlah ${widget.unitName}',
      content: AppTextField(
        controller: _quantityController,
        labelText: 'Kuantitas',
        keyboardType: widget.product.allowDecimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            final quantity = double.tryParse(_quantityController.text);
            if (quantity != null && quantity > 0) {
              Navigator.pop(context, quantity);
            }
          },
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}

