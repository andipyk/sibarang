import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../core/theme/app_theme.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/product/product_list_item.dart';
import '../../../core/models/product.dart';
import '../../../core/models/stock_movement.dart';
import '../../../core/database/app_database.dart' hide Product;
import 'dart:math';

class StockInScreen extends ConsumerStatefulWidget {
  const StockInScreen({super.key});

  @override
  ConsumerState<StockInScreen> createState() => _StockInScreenState();
}

class _StockInScreenState extends ConsumerState<StockInScreen> {
  final _searchController = TextEditingController();
  Product? _selectedProduct;
  String? _selectedUnit;
  final _quantityController = TextEditingController();
  DateTime? _expiryDate;
  final _batchController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _quantityController.dispose();
    _batchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectProduct(Product product) async {
    setState(() {
      _selectedProduct = product;
      _selectedUnit = product.baseUnit;
    });

    final units = await ref.read(productRepositoryProvider).getProductUnits(product.id);
    if (units.isNotEmpty) {
      final unitNames = [product.baseUnit, ...units.map((u) => u.name)];
      final selected = await showDialog<String>(
        context: context,
        builder: (context) => _UnitSelectionDialog(units: unitNames),
      );
      if (selected != null) {
        setState(() {
          _selectedUnit = selected;
        });
      }
    }
  }

  Future<void> _saveStockIn() async {
    if (_selectedProduct == null || _selectedUnit == null || _quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua field')),
      );
      return;
    }

    // Validate expiry and batch if required
    if (_selectedProduct!.trackExpiry && _expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal kadaluwarsa wajib diisi')),
      );
      return;
    }

    if (_selectedProduct!.trackBatch && _batchController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor batch wajib diisi')),
      );
      return;
    }

    final quantity = double.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kuantitas tidak valid')),
      );
      return;
    }

    // Get conversion factor
    double conversionFactor = 1.0;
    if (_selectedUnit != _selectedProduct!.baseUnit) {
      final units = await ref.read(productRepositoryProvider).getProductUnits(_selectedProduct!.id);
      final unit = units.firstWhere(
        (u) => u.name == _selectedUnit,
        orElse: () => units.first,
      );
      conversionFactor = unit.conversionFactor;
    }

    final quantityInBaseUnit = quantity * conversionFactor;

    // Save to database
    final db = ref.read(appDatabaseProvider);
    final movementId = 'movement_${Random().nextInt(100000)}';
    final user = ref.read(authStateProvider).value;
    final userId = user?.id ?? 'user_1';

    await db.into(db.stockMovements).insert(StockMovementsCompanion(
      id: Value(movementId),
      productId: Value(_selectedProduct!.id),
      type: const Value('in'),
      quantity: Value(quantityInBaseUnit),
      unitName: Value(_selectedUnit!),
      conversionFactor: Value(conversionFactor),
      notes: Value(_notesController.text.isEmpty ? null : _notesController.text),
      expiryDate: Value(_expiryDate),
      batchNumber: Value(_batchController.text.isEmpty ? null : _batchController.text),
      movementDate: Value(DateTime.now()),
      userId: Value(userId),
      createdAt: Value(DateTime.now()),
    ));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok masuk berhasil disimpan')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(filteredProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Masuk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Search
            AppTextField(
              controller: _searchController,
              hintText: 'Cari barang...',
              prefixIcon: Icons.search,
              onChanged: (value) {
                ref.read(productSearchProvider.notifier).state = value;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            // Product List
            SizedBox(
              height: 200,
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
                        onTap: () => _selectProduct(product),
                      );
                    },
                  );
                },
                loading: () => const Center(child: LoadingIndicator()),
                error: (error, stack) => ErrorState(
                  message: error.toString(),
                  onRetry: () {
                    ref.refresh(filteredProductsProvider);
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Selected Product Info
            if (_selectedProduct != null) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedProduct!.name,
                      style: AppTextStyles.h5,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Satuan: $_selectedUnit',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Quantity
              AppTextField(
                controller: _quantityController,
                labelText: 'Kuantitas ($_selectedUnit)',
                keyboardType: _selectedProduct!.allowDecimal
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.md),
              // Expiry Date (if required)
              if (_selectedProduct!.trackExpiry) ...[
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tanggal Kadaluwarsa'),
                    subtitle: Text(
                      _expiryDate == null
                          ? 'Pilih tanggal'
                          : _expiryDate!.toString().split(' ')[0],
                      style: AppTextStyles.bodyMedium,
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 3650)),
                      );
                      if (date != null) {
                        setState(() {
                          _expiryDate = date;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              // Batch Number (if required)
              if (_selectedProduct!.trackBatch) ...[
                AppTextField(
                  controller: _batchController,
                  labelText: 'Nomor Batch',
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              // Notes
              AppTextField(
                controller: _notesController,
                labelText: 'Catatan (opsional)',
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.lg),
              // Save Button
              AppButton(
                label: 'Simpan Stok Masuk',
                onPressed: _saveStockIn,
                variant: AppButtonVariant.primary,
                isFullWidth: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UnitSelectionDialog extends StatelessWidget {
  final List<String> units;

  const _UnitSelectionDialog({required this.units});

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: 'Pilih Satuan',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: units.map((unit) {
          return ListTile(
            title: Text(unit),
            onTap: () {
              Navigator.pop(context, unit);
            },
          );
        }).toList(),
      ),
    );
  }
}

