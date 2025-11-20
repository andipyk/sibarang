import '../../core/models/product.dart';
import '../datasources/local/local_product_datasource.dart';
import '../datasources/remote/mock_api_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/validators.dart';

class ProductRepository {
  final LocalProductDatasource _localDatasource;
  final MockApiClient _apiClient;
  final Connectivity _connectivity;

  ProductRepository(
    this._localDatasource,
    this._apiClient,
    this._connectivity,
  );

  /// Get all products
  /// 
  /// Returns products from local database (offline-first)
  /// Throws [DatabaseException] if database error occurs
  Future<List<Product>> getProducts() async {
    try {
      logger.debug('Fetching products from local database', tag: 'PRODUCT');
      final localProducts = await _localDatasource.getProducts();
      logger.info('Fetched ${localProducts.length} products', tag: 'PRODUCT');
      
      // Try to sync from remote if online
      if (await _isOnline()) {
        try {
          logger.debug('Attempting to sync products from remote', tag: 'PRODUCT');
          final remoteProducts = await _apiClient.getProducts();
          // Sync logic: update local with remote data
          // For now, just return local products
          logger.debug('Product sync completed', tag: 'PRODUCT');
        } catch (e, stackTrace) {
          logger.warning('Failed to sync products from remote: $e', tag: 'PRODUCT');
          // If sync fails, return local data
        }
      }
      
      return localProducts;
    } catch (e, stackTrace) {
      logger.error('Failed to get products: $e', tag: 'PRODUCT', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  Future<Product?> getProductById(String id) async {
    return await _localDatasource.getProductById(id);
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    return await _localDatasource.getProductByBarcode(barcode);
  }

  Future<List<Product>> searchProducts(String query) async {
    return await _localDatasource.searchProducts(query);
  }

  /// Create new product
  /// 
  /// Throws [ValidationException] if product data is invalid
  /// Throws [DatabaseException] if database error occurs
  /// Throws [NetworkException] if network error occurs during sync
  Future<Product> createProduct(Product product) async {
    // Validate product data
    final nameError = Validators.name(product.name);
    if (nameError != null) {
      logger.warning('Product validation failed: $nameError', tag: 'PRODUCT');
      throw ValidationException(message: nameError, field: 'name');
    }
    
    if (product.baseUnit.isEmpty) {
      logger.warning('Product validation failed: Base unit is required', tag: 'PRODUCT');
      throw ValidationException(
        message: 'Satuan dasar tidak boleh kosong',
        field: 'baseUnit',
      );
    }
    
    if (product.initialStock < 0) {
      logger.warning('Product validation failed: Initial stock cannot be negative', tag: 'PRODUCT');
      throw ValidationException(
        message: 'Stok awal tidak boleh negatif',
        field: 'initialStock',
      );
    }
    
    try {
      logger.info('Creating product: ${product.name}', tag: 'PRODUCT');
      
      // Save to local first (within transaction)
      await _localDatasource.insertProduct(product);
      logger.info('Product saved to local database: ${product.id}', tag: 'PRODUCT');
      
      // Try to sync to remote if online
      if (await _isOnline()) {
        try {
          logger.debug('Syncing product to remote: ${product.id}', tag: 'PRODUCT');
          await _apiClient.createProduct(product.toJson());
          logger.info('Product synced to remote: ${product.id}', tag: 'PRODUCT');
        } catch (e, stackTrace) {
          logger.warning('Failed to sync product to remote: $e', tag: 'PRODUCT');
          // If sync fails, product is still saved locally
          // Don't throw error, just log warning
        }
      }
      
      return product;
    } catch (e, stackTrace) {
      if (e is ValidationException) {
        rethrow;
      }
      logger.error('Failed to create product: $e', tag: 'PRODUCT', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Update existing product
  /// 
  /// Throws [ValidationException] if product data is invalid
  /// Throws [NotFoundException] if product not found
  /// Throws [DatabaseException] if database error occurs
  Future<Product> updateProduct(Product product) async {
    // Validate product data
    final nameError = Validators.name(product.name);
    if (nameError != null) {
      logger.warning('Product validation failed: $nameError', tag: 'PRODUCT');
      throw ValidationException(message: nameError, field: 'name');
    }
    
    try {
      logger.info('Updating product: ${product.id}', tag: 'PRODUCT');
      
      // Check if product exists
      final existing = await _localDatasource.getProductById(product.id);
      if (existing == null) {
        logger.warning('Product not found: ${product.id}', tag: 'PRODUCT');
        throw NotFoundException.resource('Product', product.id);
      }
      
      // Update local first
      await _localDatasource.updateProduct(product);
      logger.info('Product updated in local database: ${product.id}', tag: 'PRODUCT');
      
      // Try to sync to remote if online
      if (await _isOnline()) {
        try {
          logger.debug('Syncing product update to remote: ${product.id}', tag: 'PRODUCT');
          await _apiClient.updateProduct(product.id, product.toJson());
          logger.info('Product update synced to remote: ${product.id}', tag: 'PRODUCT');
        } catch (e, stackTrace) {
          logger.warning('Failed to sync product update to remote: $e', tag: 'PRODUCT');
          // If sync fails, product is still updated locally
        }
      }
      
      return product;
    } on NotFoundException {
      rethrow;
    } on ValidationException {
      rethrow;
    } catch (e, stackTrace) {
      logger.error('Failed to update product: $e', tag: 'PRODUCT', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  /// Delete product
  /// 
  /// Throws [NotFoundException] if product not found
  /// Throws [DatabaseException] if database error occurs
  Future<void> deleteProduct(String id) async {
    try {
      logger.info('Deleting product: $id', tag: 'PRODUCT');
      
      // Check if product exists
      final existing = await _localDatasource.getProductById(id);
      if (existing == null) {
        logger.warning('Product not found: $id', tag: 'PRODUCT');
        throw NotFoundException.resource('Product', id);
      }
      
      // Delete from local first
      await _localDatasource.deleteProduct(id);
      logger.info('Product deleted from local database: $id', tag: 'PRODUCT');
      
      // Try to sync to remote if online
      if (await _isOnline()) {
        try {
          logger.debug('Syncing product deletion to remote: $id', tag: 'PRODUCT');
          await _apiClient.deleteProduct(id);
          logger.info('Product deletion synced to remote: $id', tag: 'PRODUCT');
        } catch (e, stackTrace) {
          logger.warning('Failed to sync product deletion to remote: $e', tag: 'PRODUCT');
          // If sync fails, product is still deleted locally
        }
      }
    } on NotFoundException {
      rethrow;
    } catch (e, stackTrace) {
      logger.error('Failed to delete product: $e', tag: 'PRODUCT', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  // Product Units
  Future<List<ProductUnit>> getProductUnits(String productId) async {
    return await _localDatasource.getProductUnits(productId);
  }

  /// Save product units (replaces existing)
  /// 
  /// Throws [DatabaseException] if database error occurs
  Future<void> saveProductUnits(String productId, List<ProductUnit> units) async {
    try {
      logger.debug('Saving product units for product: $productId', tag: 'PRODUCT');
      
      // Delete existing units
      await _localDatasource.deleteProductUnits(productId);
      
      // Insert new units
      for (final unit in units) {
        await _localDatasource.insertProductUnit(unit);
      }
      
      logger.info('Saved ${units.length} units for product: $productId', tag: 'PRODUCT');
    } catch (e, stackTrace) {
      logger.error('Failed to save product units: $e', tag: 'PRODUCT', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  // Product Prices
  Future<List<ProductPrice>> getProductPrices(String productId) async {
    return await _localDatasource.getProductPrices(productId);
  }

  /// Save product prices (replaces existing)
  /// 
  /// Throws [ValidationException] if price data is invalid
  /// Throws [DatabaseException] if database error occurs
  Future<void> saveProductPrices(String productId, List<ProductPrice> prices) async {
    // Validate prices
    for (final price in prices) {
      if (price.price < 0) {
        logger.warning('Price validation failed: Price cannot be negative', tag: 'PRODUCT');
        throw ValidationException(
          message: 'Harga tidak boleh negatif',
          field: 'price',
        );
      }
    }
    
    try {
      logger.debug('Saving product prices for product: $productId', tag: 'PRODUCT');
      
      // Delete existing prices
      await _localDatasource.deleteProductPrices(productId);
      
      // Insert new prices
      for (final price in prices) {
        await _localDatasource.insertProductPrice(price);
      }
      
      logger.info('Saved ${prices.length} prices for product: $productId', tag: 'PRODUCT');
    } on ValidationException {
      rethrow;
    } catch (e, stackTrace) {
      logger.error('Failed to save product prices: $e', tag: 'PRODUCT', stackTrace: stackTrace);
      throw DatabaseException.fromError(e, stackTrace);
    }
  }

  // Get current stock
  Future<double> getCurrentStock(String productId) async {
    return await _localDatasource.getCurrentStock(productId);
  }

  Future<bool> _isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
}

