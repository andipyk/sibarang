import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Search
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Cari barang...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                ref.read(productSearchProvider.notifier).state = value;
              },
            ),
            const SizedBox(height: 16),
            // Product List
            SizedBox(
              height: 200,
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
                        onTap: () => _selectProduct(product),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(child: Text('Error: $error')),
              ),
            ),
            const SizedBox(height: 24),
            // Selected Product Info
            if (_selectedProduct != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedProduct!.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Satuan: $_selectedUnit'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Quantity
              TextField(
                controller: _quantityController,
                keyboardType: _selectedProduct!.allowDecimal
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Kuantitas ($_selectedUnit)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              // Expiry Date (if required)
              if (_selectedProduct!.trackExpiry) ...[
                ListTile(
                  title: const Text('Tanggal Kadaluwarsa'),
                  subtitle: Text(_expiryDate == null
                      ? 'Pilih tanggal'
                      : _expiryDate!.toString().split(' ')[0]),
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
                const SizedBox(height: 8),
              ],
              // Batch Number (if required)
              if (_selectedProduct!.trackBatch) ...[
                TextField(
                  controller: _batchController,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Batch',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // Notes
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              // Save Button
              ElevatedButton(
                onPressed: _saveStockIn,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simpan Stok Masuk'),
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
    return AlertDialog(
      title: const Text('Pilih Satuan'),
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

