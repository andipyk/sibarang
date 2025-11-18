import 'package:mobile_scanner/mobile_scanner.dart';
import '../core/models/product.dart';
import '../data/repositories/product_repository.dart';

class BarcodeService {
  final ProductRepository _productRepository;

  BarcodeService(this._productRepository);

  Future<Product?> scanAndGetProduct() async {
    // This will be used in the POS screen
    // The actual scanning will be handled by MobileScanner widget
    // This service provides helper methods
    return null;
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    return await _productRepository.getProductByBarcode(barcode);
  }
}

