import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../../core/models/user.dart';
import '../../../core/models/product.dart';
import '../../../core/models/transaction.dart';

class MockApiClient {
  // Simulasi delay network
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // Authentication
  Future<Map<String, dynamic>> login(String email, String password) async {
    await _simulateDelay();
    
    // Mock: accept any email/password, return mock user
    return {
      'success': true,
      'data': {
        'user': {
          'id': 'user_1',
          'email': email,
          'name': email.split('@')[0],
          'role': email.contains('owner') ? 'owner' : 'staff',
          'phoneNumber': null,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        'token': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
      },
    };
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
  ) async {
    await _simulateDelay();
    
    return {
      'success': true,
      'data': {
        'user': {
          'id': 'user_${DateTime.now().millisecondsSinceEpoch}',
          'email': email,
          'name': name,
          'role': 'owner', // First user is always owner
          'phoneNumber': null,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        'token': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
      },
    };
  }

  // Products
  Future<List<Map<String, dynamic>>> getProducts() async {
    await _simulateDelay();
    
    return [
      {
        'id': 'prod_1',
        'name': 'Kabel NYM',
        'sku': 'CBL-NYM-001',
        'barcode': '1234567890123',
        'category': 'Kabel',
        'baseUnit': 'Meter',
        'initialStock': 100.0,
        'allowDecimal': true,
        'trackExpiry': false,
        'trackBatch': false,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    ];
  }

  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> product) async {
    await _simulateDelay();
    
    return {
      'success': true,
      'data': {
        ...product,
        'id': 'prod_${DateTime.now().millisecondsSinceEpoch}',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    };
  }

  Future<Map<String, dynamic>> updateProduct(
    String id,
    Map<String, dynamic> product,
  ) async {
    await _simulateDelay();
    
    return {
      'success': true,
      'data': {
        ...product,
        'id': id,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    };
  }

  Future<bool> deleteProduct(String id) async {
    await _simulateDelay();
    return true;
  }

  // Transactions
  Future<Map<String, dynamic>> createTransaction(
    Map<String, dynamic> transaction,
  ) async {
    await _simulateDelay();
    
    return {
      'success': true,
      'data': {
        ...transaction,
        'id': 'trans_${DateTime.now().millisecondsSinceEpoch}',
        'syncStatus': 'synced',
        'syncedAt': DateTime.now().toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      },
    };
  }

  // Sync
  Future<Map<String, dynamic>> syncTransactions(
    List<Map<String, dynamic>> transactions,
  ) async {
    await _simulateDelay();
    
    return {
      'success': true,
      'data': {
        'synced': transactions.length,
        'failed': 0,
      },
    };
  }

  // Error simulation (optional, for testing)
  Future<void> simulateError() async {
    throw Exception('Mock API Error');
  }
}

