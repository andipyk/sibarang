import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../core/theme/app_theme.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_state.dart';
import '../../../core/utils/date_formatter.dart';

class StockCardScreen extends ConsumerStatefulWidget {
  const StockCardScreen({super.key});

  @override
  ConsumerState<StockCardScreen> createState() => _StockCardScreenState();
}

class _StockCardScreenState extends ConsumerState<StockCardScreen> {
  String? _selectedProductId;

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kartu Stok'),
      ),
      body: Column(
        children: [
          // Product Selector
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: productsAsync.when(
              data: (products) {
                return DropdownButtonFormField<String>(
                  value: _selectedProductId,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Barang',
                  ),
                  items: products.map((product) {
                    return DropdownMenuItem(
                      value: product.id,
                      child: Text(product.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedProductId = value;
                    });
                  },
                );
              },
              loading: () => const LoadingIndicator(),
              error: (_, __) => const ErrorState(message: 'Gagal memuat data produk'),
            ),
          ),
          // Stock Card Table
          if (_selectedProductId != null)
            Expanded(
              child: _StockCardTable(productId: _selectedProductId!),
            ),
        ],
      ),
    );
  }
}

class _StockCardTable extends ConsumerStatefulWidget {
  final String productId;

  const _StockCardTable({required this.productId});

  @override
  ConsumerState<_StockCardTable> createState() => _StockCardTableState();
}

class _StockCardTableState extends ConsumerState<_StockCardTable> {
  List<Map<String, dynamic>> _stockMovements = [];
  double _currentStock = 0.0;

  @override
  void initState() {
    super.initState();
    _loadStockCard();
  }

  Future<void> _loadStockCard() async {
    final db = ref.read(appDatabaseProvider);
    final product = await ref.read(productRepositoryProvider).getProductById(widget.productId);
    if (product == null) return;

    final movements = await (db.select(db.stockMovements)
          ..where((m) => m.productId.equals(widget.productId))
          ..orderBy([(m) => OrderingTerm.asc(m.movementDate)]))
        .get();

    double stock = product.initialStock;
    final movementsList = <Map<String, dynamic>>[];

    // Add initial stock
    movementsList.add({
      'date': product.createdAt ?? DateTime.now(),
      'description': 'Stok Awal',
      'in': null,
      'out': null,
      'stock': stock,
    });

    for (final movement in movements) {
      if (movement.type == 'in') {
        stock += movement.quantity;
        movementsList.add({
          'date': movement.movementDate,
          'description': 'Stok Masuk',
          'in': movement.quantity,
          'out': null,
          'stock': stock,
        });
      } else if (movement.type == 'out') {
        stock -= movement.quantity;
        movementsList.add({
          'date': movement.movementDate,
          'description': 'Stok Keluar',
          'in': null,
          'out': movement.quantity,
          'stock': stock,
        });
      }
    }

    setState(() {
      _stockMovements = movementsList;
      _currentStock = stock;
    });
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productProvider(widget.productId));

    return productAsync.when(
      data: (product) {
        if (product == null) {
          return const Center(child: Text('Barang tidak ditemukan'));
        }

        return Column(
          children: [
            // Current Stock Summary
            AppCard(
              margin: const EdgeInsets.all(AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stok Saat Ini:',
                    style: AppTextStyles.h5,
                  ),
                  Text(
                    '$_currentStock ${product.baseUnit}',
                    style: AppTextStyles.h4.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            // Table
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Tanggal')),
                    DataColumn(label: Text('Keterangan')),
                    DataColumn(label: Text('Masuk')),
                    DataColumn(label: Text('Keluar')),
                    DataColumn(label: Text('Stok Akhir')),
                  ],
                  rows: _stockMovements.map((movement) {
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          DateFormatter.formatDate(movement['date'] as DateTime),
                        )),
                        DataCell(Text(movement['description'] as String)),
                        DataCell(Text(
                          movement['in'] != null
                              ? '${movement['in']} ${product.baseUnit}'
                              : '-',
                        )),
                        DataCell(Text(
                          movement['out'] != null
                              ? '${movement['out']} ${product.baseUnit}'
                              : '-',
                        )),
                        DataCell(Text(
                          '${movement['stock']} ${product.baseUnit}',
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: LoadingIndicator()),
      error: (error, stack) => ErrorState(
        message: error.toString(),
        onRetry: () {
          ref.refresh(productProvider(widget.productId));
        },
      ),
    );
  }
}

