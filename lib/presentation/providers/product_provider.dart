import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/datasources/local/local_product_datasource.dart';
import '../../data/datasources/remote/mock_api_client.dart';
import '../../core/database/app_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../providers/auth_provider.dart';

final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    LocalProductDatasource(ref.read(appDatabaseProvider)),
    ref.read(mockApiClientProvider),
    ref.read(connectivityProvider),
  );
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.read(productRepositoryProvider);
  return await repository.getProducts();
});

final productSearchProvider = StateProvider<String>((ref) => '');

final filteredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.read(productRepositoryProvider);
  final searchQuery = ref.watch(productSearchProvider);
  
  if (searchQuery.isEmpty) {
    return await repository.getProducts();
  }
  
  return await repository.searchProducts(searchQuery);
});

final productProvider = FutureProvider.family<Product?, String>((ref, productId) async {
  final repository = ref.read(productRepositoryProvider);
  return await repository.getProductById(productId);
});

final productUnitsProvider = FutureProvider.family<List<ProductUnit>, String>((ref, productId) async {
  final repository = ref.read(productRepositoryProvider);
  return await repository.getProductUnits(productId);
});

final productPricesProvider = FutureProvider.family<List<ProductPrice>, String>((ref, productId) async {
  final repository = ref.read(productRepositoryProvider);
  return await repository.getProductPrices(productId);
});

final productStockProvider = FutureProvider.family<double, String>((ref, productId) async {
  final repository = ref.read(productRepositoryProvider);
  return await repository.getCurrentStock(productId);
});

