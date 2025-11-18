import '../../core/models/product.dart';
import '../datasources/local/local_product_datasource.dart';
import '../datasources/remote/mock_api_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ProductRepository {
  final LocalProductDatasource _localDatasource;
  final MockApiClient _apiClient;
  final Connectivity _connectivity;

  ProductRepository(
    this._localDatasource,
    this._apiClient,
    this._connectivity,
  );

  Future<List<Product>> getProducts() async {
    // Always get from local first (offline-first)
    final localProducts = await _localDatasource.getProducts();
    
    // Try to sync from remote if online
    if (await _isOnline()) {
      try {
        final remoteProducts = await _apiClient.getProducts();
        // Sync logic: update local with remote data
        // For now, just return local products
      } catch (e) {
        // If sync fails, return local data
      }
    }
    
    return localProducts;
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

  Future<Product> createProduct(Product product) async {
    // Save to local first
    await _localDatasource.insertProduct(product);
    
    // Try to sync to remote if online
    if (await _isOnline()) {
      try {
        await _apiClient.createProduct(product.toJson());
      } catch (e) {
        // If sync fails, product is still saved locally
      }
    }
    
    return product;
  }

  Future<Product> updateProduct(Product product) async {
    // Update local first
    await _localDatasource.updateProduct(product);
    
    // Try to sync to remote if online
    if (await _isOnline()) {
      try {
        await _apiClient.updateProduct(product.id, product.toJson());
      } catch (e) {
        // If sync fails, product is still updated locally
      }
    }
    
    return product;
  }

  Future<void> deleteProduct(String id) async {
    // Delete from local first
    await _localDatasource.deleteProduct(id);
    
    // Try to sync to remote if online
    if (await _isOnline()) {
      try {
        await _apiClient.deleteProduct(id);
      } catch (e) {
        // If sync fails, product is still deleted locally
      }
    }
  }

  // Product Units
  Future<List<ProductUnit>> getProductUnits(String productId) async {
    return await _localDatasource.getProductUnits(productId);
  }

  Future<void> saveProductUnits(String productId, List<ProductUnit> units) async {
    // Delete existing units
    await _localDatasource.deleteProductUnits(productId);
    
    // Insert new units
    for (final unit in units) {
      await _localDatasource.insertProductUnit(unit);
    }
  }

  // Product Prices
  Future<List<ProductPrice>> getProductPrices(String productId) async {
    return await _localDatasource.getProductPrices(productId);
  }

  Future<void> saveProductPrices(String productId, List<ProductPrice> prices) async {
    // Delete existing prices
    await _localDatasource.deleteProductPrices(productId);
    
    // Insert new prices
    for (final price in prices) {
      await _localDatasource.insertProductPrice(price);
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

