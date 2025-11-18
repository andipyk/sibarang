import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart' hide Product, ProductUnit, ProductPrice;
import '../../../core/models/product.dart';

class LocalProductDatasource {
  final AppDatabase _db;

  LocalProductDatasource(this._db);

  // Products
  Future<List<Product>> getProducts() async {
    final products = await _db.select(_db.products).get();
    return products.map((p) => Product(
          id: p.id,
          name: p.name,
          sku: p.sku,
          barcode: p.barcode,
          category: p.category,
          baseUnit: p.baseUnit,
          initialStock: p.initialStock,
          allowDecimal: p.allowDecimal,
          trackExpiry: p.trackExpiry,
          trackBatch: p.trackBatch,
          createdAt: p.createdAt,
          updatedAt: p.updatedAt,
        )).toList();
  }

  Future<Product?> getProductById(String id) async {
    final product = await (_db.select(_db.products)
          ..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    
    if (product == null) return null;
    
    return Product(
      id: product.id,
      name: product.name,
      sku: product.sku,
      barcode: product.barcode,
      category: product.category,
      baseUnit: product.baseUnit,
      initialStock: product.initialStock,
      allowDecimal: product.allowDecimal,
      trackExpiry: product.trackExpiry,
      trackBatch: product.trackBatch,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    final product = await (_db.select(_db.products)
          ..where((p) => p.barcode.equals(barcode)))
        .getSingleOrNull();
    
    if (product == null) return null;
    
    return Product(
      id: product.id,
      name: product.name,
      sku: product.sku,
      barcode: product.barcode,
      category: product.category,
      baseUnit: product.baseUnit,
      initialStock: product.initialStock,
      allowDecimal: product.allowDecimal,
      trackExpiry: product.trackExpiry,
      trackBatch: product.trackBatch,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );
  }

  Future<List<Product>> searchProducts(String query) async {
    final products = await (_db.select(_db.products)
          ..where((p) => p.name.like('%$query%') | p.sku.like('%$query%') | p.barcode.like('%$query%')))
        .get();
    
    return products.map((p) => Product(
          id: p.id,
          name: p.name,
          sku: p.sku,
          barcode: p.barcode,
          category: p.category,
          baseUnit: p.baseUnit,
          initialStock: p.initialStock,
          allowDecimal: p.allowDecimal,
          trackExpiry: p.trackExpiry,
          trackBatch: p.trackBatch,
          createdAt: p.createdAt,
          updatedAt: p.updatedAt,
        )).toList();
  }

  Future<String> insertProduct(Product product) async {
    await _db.into(_db.products).insert(ProductsCompanion(
      id: Value(product.id),
      name: Value(product.name),
      sku: Value(product.sku),
      barcode: Value(product.barcode),
      category: Value(product.category),
      baseUnit: Value(product.baseUnit),
      initialStock: Value(product.initialStock),
      allowDecimal: Value(product.allowDecimal),
      trackExpiry: Value(product.trackExpiry),
      trackBatch: Value(product.trackBatch),
      createdAt: Value(product.createdAt),
      updatedAt: Value(product.updatedAt),
    ));
    return product.id;
  }

  Future<void> updateProduct(Product product) async {
    await (_db.update(_db.products)..where((p) => p.id.equals(product.id)))
        .write(ProductsCompanion(
      name: Value(product.name),
      sku: Value(product.sku),
      barcode: Value(product.barcode),
      category: Value(product.category),
      baseUnit: Value(product.baseUnit),
      initialStock: Value(product.initialStock),
      allowDecimal: Value(product.allowDecimal),
      trackExpiry: Value(product.trackExpiry),
      trackBatch: Value(product.trackBatch),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> deleteProduct(String id) async {
    await (_db.delete(_db.products)..where((p) => p.id.equals(id))).go();
  }

  // Product Units
  Future<List<ProductUnit>> getProductUnits(String productId) async {
    final units = await (_db.select(_db.productUnits)
          ..where((u) => u.productId.equals(productId)))
        .get();
    
    return units.map((u) => ProductUnit(
          id: u.id,
          productId: u.productId,
          name: u.name,
          conversionFactor: u.conversionFactor,
        )).toList();
  }

  Future<void> insertProductUnit(ProductUnit unit) async {
    await _db.into(_db.productUnits).insert(ProductUnitsCompanion(
      id: Value(unit.id),
      productId: Value(unit.productId),
      name: Value(unit.name),
      conversionFactor: Value(unit.conversionFactor),
    ));
  }

  Future<void> deleteProductUnits(String productId) async {
    await (_db.delete(_db.productUnits)
          ..where((u) => u.productId.equals(productId)))
        .go();
  }

  // Product Prices
  Future<List<ProductPrice>> getProductPrices(String productId) async {
    final prices = await (_db.select(_db.productPrices)
          ..where((p) => p.productId.equals(productId)))
        .get();
    
    return prices.map((p) => ProductPrice(
          id: p.id,
          productId: p.productId,
          unitName: p.unitName,
          price: p.price,
        )).toList();
  }

  Future<void> insertProductPrice(ProductPrice price) async {
    await _db.into(_db.productPrices).insert(ProductPricesCompanion(
      id: Value(price.id),
      productId: Value(price.productId),
      unitName: Value(price.unitName),
      price: Value(price.price),
    ));
  }

  Future<void> deleteProductPrices(String productId) async {
    await (_db.delete(_db.productPrices)
          ..where((p) => p.productId.equals(productId)))
        .go();
  }

  // Get current stock (sum of movements)
  Future<double> getCurrentStock(String productId) async {
    final product = await getProductById(productId);
    if (product == null) return 0.0;

    final movements = await (_db.select(_db.stockMovements)
          ..where((m) => m.productId.equals(productId)))
        .get();

    double stock = product.initialStock;
    for (final movement in movements) {
      if (movement.type == 'in' || movement.type == 'adjustment') {
        stock += movement.quantity;
      } else if (movement.type == 'out') {
        stock -= movement.quantity;
      }
    }

    return stock;
  }
}

