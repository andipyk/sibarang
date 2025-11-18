import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../widgets/sync_status_indicator.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/models/transaction.dart';
import '../../../core/database/app_database.dart';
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
      builder: (context) => _UnitSelectionDialog(
        baseUnit: product.baseUnit,
        units: units,
        prices: prices,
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
              color: Colors.grey[100],
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Keranjang',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${cart.length} item',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: cart.isEmpty
                        ? const Center(child: Text('Keranjang kosong'))
                        : ListView.builder(
                            itemCount: cart.length,
                            itemBuilder: (context, index) {
                              final item = cart[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: ListTile(
                                  title: Text(item.productName),
                                  subtitle: Text(
                                    '${item.quantity} ${item.unitName} x ${CurrencyFormatter.format(item.pricePerUnit)}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        CurrencyFormatter.format(item.totalPrice),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () {
                                          // Edit price dialog
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete),
                                        onPressed: () {
                                          ref.read(cartProvider.notifier)
                                              .removeItem(index);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.blue,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(total),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Search Section
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Cari barang atau scan barcode...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          ref.read(productSearchProvider.notifier).state = value;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: _scanBarcode,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: productsAsync.when(
                    data: (products) {
                      if (products.isEmpty) {
                        return const Center(child: Text('Tidak ada barang'));
                      }
                      return ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ListTile(
                            title: Text(product.name),
                            subtitle: Text(product.category ?? ''),
                            trailing: const Icon(Icons.add),
                            onTap: () => _addProductToCart(product.id),
                          );
                        },
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, stack) => Center(
                      child: Text('Error: $error'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: cart.isEmpty ? null : _checkout,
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

    return AlertDialog(
      title: const Text('Pilih Satuan'),
      content: Column(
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
    return AlertDialog(
      title: Text('Jumlah ${widget.unitName}'),
      content: TextField(
        controller: _quantityController,
        keyboardType: widget.product.allowDecimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Kuantitas',
        ),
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

