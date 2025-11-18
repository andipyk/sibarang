import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import '../../../core/models/product.dart';
import '../../providers/product_provider.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _categoryController = TextEditingController();
  final _baseUnitController = TextEditingController();
  final _initialStockController = TextEditingController();
  
  bool _allowDecimal = false;
  bool _trackExpiry = false;
  bool _trackBatch = false;

  List<ProductUnit> _units = [];
  List<ProductPrice> _prices = [];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _loadProductData();
    } else {
      _addBaseUnitPrice();
    }
  }

  void _loadProductData() {
    final product = widget.product!;
    _nameController.text = product.name;
    _skuController.text = product.sku ?? '';
    _barcodeController.text = product.barcode ?? '';
    _categoryController.text = product.category ?? '';
    _baseUnitController.text = product.baseUnit;
    _initialStockController.text = product.initialStock.toString();
    _allowDecimal = product.allowDecimal;
    _trackExpiry = product.trackExpiry;
    _trackBatch = product.trackBatch;
  }

  void _addBaseUnitPrice() {
    if (_baseUnitController.text.isNotEmpty) {
      _prices.add(ProductPrice(
        id: 'price_${Random().nextInt(10000)}',
        productId: '',
        unitName: _baseUnitController.text,
        price: 0.0,
      ));
    }
  }

  void _addUnit() {
    showDialog(
      context: context,
      builder: (context) => _AddUnitDialog(
        onAdd: (name, conversionFactor) {
          setState(() {
            _units.add(ProductUnit(
              id: 'unit_${Random().nextInt(10000)}',
              productId: '',
              name: name,
              conversionFactor: conversionFactor,
            ));
            // Add price for new unit
            _prices.add(ProductPrice(
              id: 'price_${Random().nextInt(10000)}',
              productId: '',
              unitName: name,
              price: 0.0,
            ));
          });
        },
      ),
    );
  }

  void _addPrice() {
    showDialog(
      context: context,
      builder: (context) => _AddPriceDialog(
        units: [
          _baseUnitController.text,
          ..._units.map((u) => u.name),
        ],
        onAdd: (unitName, price) {
          setState(() {
            _prices.add(ProductPrice(
              id: 'price_${Random().nextInt(10000)}',
              productId: '',
              unitName: unitName,
              price: price,
            ));
          });
        },
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      final productId = widget.product?.id ?? 'prod_${Random().nextInt(100000)}';
      
      final product = Product(
        id: productId,
        name: _nameController.text.trim(),
        sku: _skuController.text.trim().isEmpty ? null : _skuController.text.trim(),
        barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
        category: _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim(),
        baseUnit: _baseUnitController.text.trim(),
        initialStock: double.tryParse(_initialStockController.text) ?? 0.0,
        allowDecimal: _allowDecimal,
        trackExpiry: _trackExpiry,
        trackBatch: _trackBatch,
        createdAt: widget.product?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repository = ref.read(productRepositoryProvider);
      
      if (widget.product == null) {
        await repository.createProduct(product);
      } else {
        await repository.updateProduct(product);
      }

      // Save units and prices
      for (final unit in _units) {
        await repository.saveProductUnits(productId, _units);
      }
      
      for (final price in _prices) {
        await repository.saveProductPrices(productId, _prices);
      }

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _categoryController.dispose();
    _baseUnitController.dispose();
    _initialStockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Tambah Barang' : 'Edit Barang'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Basic Info
              const Text(
                'Informasi Dasar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama barang tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _skuController,
                decoration: const InputDecoration(
                  labelText: 'SKU',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _barcodeController,
                decoration: const InputDecoration(
                  labelText: 'Barcode',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              
              // Satuan & Stok
              const Text(
                'Satuan & Stok',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _baseUnitController,
                decoration: const InputDecoration(
                  labelText: 'Satuan Dasar',
                  hintText: 'Pcs, Meter, Gram',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Satuan dasar tidak boleh kosong';
                  }
                  return null;
                },
                onChanged: (value) {
                  if (_prices.isEmpty && value.isNotEmpty) {
                    _addBaseUnitPrice();
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _initialStockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok Awal',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Stok awal tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Izinkan Kuantitas Desimal'),
                value: _allowDecimal,
                onChanged: (value) {
                  setState(() {
                    _allowDecimal = value ?? false;
                  });
                },
              ),
              const SizedBox(height: 24),
              
              // Harga Jual
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Harga Jual',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: _addPrice,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Harga'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._prices.asMap().entries.map((entry) {
                final index = entry.key;
                final price = entry.value;
                return Card(
                  child: ListTile(
                    title: Text(price.unitName),
                    subtitle: Text('Rp ${price.price.toStringAsFixed(0)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        // Edit price dialog
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              
              // Konversi Satuan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Konversi Satuan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: _addUnit,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Satuan'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._units.map((unit) => Card(
                child: ListTile(
                  title: Text(unit.name),
                  subtitle: Text('1 ${unit.name} = ${unit.conversionFactor} ${_baseUnitController.text}'),
                ),
              )),
              const SizedBox(height: 24),
              
              // Fitur Opsional
              ExpansionTile(
                title: const Text('Pengaturan Lanjutan (Opsional)'),
                children: [
                  CheckboxListTile(
                    title: const Text('Lacak Tanggal Kadaluwarsa'),
                    value: _trackExpiry,
                    onChanged: (value) {
                      setState(() {
                        _trackExpiry = value ?? false;
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Lacak Nomor Batch'),
                    value: _trackBatch,
                    onChanged: (value) {
                      setState(() {
                        _trackBatch = value ?? false;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              ElevatedButton(
                onPressed: _saveProduct,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddUnitDialog extends StatefulWidget {
  final Function(String name, double conversionFactor) onAdd;

  const _AddUnitDialog({required this.onAdd});

  @override
  State<_AddUnitDialog> createState() => _AddUnitDialogState();
}

class _AddUnitDialogState extends State<_AddUnitDialog> {
  final _nameController = TextEditingController();
  final _conversionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _conversionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Satuan Lain'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Satuan Baru',
              hintText: 'Roll, Lusin, dll',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _conversionController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Kuantitas Konversi',
              hintText: '25 (artinya 1 Roll = 25 Meter)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            final conversion = double.tryParse(_conversionController.text) ?? 0.0;
            if (name.isNotEmpty && conversion > 0) {
              widget.onAdd(name, conversion);
              Navigator.pop(context);
            }
          },
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}

class _AddPriceDialog extends StatefulWidget {
  final List<String> units;
  final Function(String unitName, double price) onAdd;

  const _AddPriceDialog({
    required this.units,
    required this.onAdd,
  });

  @override
  State<_AddPriceDialog> createState() => _AddPriceDialogState();
}

class _AddPriceDialogState extends State<_AddPriceDialog> {
  String? _selectedUnit;
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Harga Jual'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            value: _selectedUnit,
            decoration: const InputDecoration(
              labelText: 'Satuan',
            ),
            items: widget.units.map((unit) {
              return DropdownMenuItem(
                value: unit,
                child: Text(unit),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedUnit = value;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Harga Jual',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            final price = double.tryParse(_priceController.text) ?? 0.0;
            if (_selectedUnit != null && price > 0) {
              widget.onAdd(_selectedUnit!, price);
              Navigator.pop(context);
            }
          },
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}

