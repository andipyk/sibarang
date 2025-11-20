/// Validation utilities for form inputs.
/// 
/// Provides reusable validators for common input types like email, password,
/// quantity, price, etc. All validators return null if valid, or an error
/// message string if invalid.
/// 
/// Usage:
/// ```dart
/// TextFormField(
///   validator: Validators.email,
/// )
/// ```
class Validators {
  /// Email validation
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }
    
    return null;
  }
  
  /// Password validation
  static String? password(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    
    if (value.length < minLength) {
      return 'Password minimal $minLength karakter';
    }
    
    return null;
  }
  
  /// Required field validation
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      final field = fieldName ?? 'Field';
      return '$field tidak boleh kosong';
    }
    
    return null;
  }
  
  /// Number validation (integer)
  static String? integer(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      final field = fieldName ?? 'Field';
      return '$field tidak boleh kosong';
    }
    
    final number = int.tryParse(value);
    if (number == null) {
      final field = fieldName ?? 'Field';
      return '$field harus berupa angka';
    }
    
    return null;
  }
  
  /// Number validation (double/decimal)
  static String? decimal(String? value, {String? fieldName, bool allowNegative = false}) {
    if (value == null || value.isEmpty) {
      final field = fieldName ?? 'Field';
      return '$field tidak boleh kosong';
    }
    
    final number = double.tryParse(value);
    if (number == null) {
      final field = fieldName ?? 'Field';
      return '$field harus berupa angka';
    }
    
    if (!allowNegative && number < 0) {
      final field = fieldName ?? 'Field';
      return '$field tidak boleh negatif';
    }
    
    return null;
  }
  
  /// Quantity validation
  static String? quantity(String? value, {bool allowDecimal = false, double? minValue}) {
    if (value == null || value.isEmpty) {
      return 'Kuantitas tidak boleh kosong';
    }
    
    if (allowDecimal) {
      final number = double.tryParse(value);
      if (number == null) {
        return 'Kuantitas harus berupa angka';
      }
      if (minValue != null && number < minValue) {
        return 'Kuantitas minimal $minValue';
      }
      if (number <= 0) {
        return 'Kuantitas harus lebih dari 0';
      }
    } else {
      final number = int.tryParse(value);
      if (number == null) {
        return 'Kuantitas harus berupa angka bulat';
      }
      if (minValue != null && number < minValue.toInt()) {
        return 'Kuantitas minimal ${minValue.toInt()}';
      }
      if (number <= 0) {
        return 'Kuantitas harus lebih dari 0';
      }
    }
    
    return null;
  }
  
  /// Price validation
  static String? price(String? value, {double? minValue}) {
    if (value == null || value.isEmpty) {
      return 'Harga tidak boleh kosong';
    }
    
    final number = double.tryParse(value);
    if (number == null) {
      return 'Harga harus berupa angka';
    }
    
    if (number < 0) {
      return 'Harga tidak boleh negatif';
    }
    
    if (minValue != null && number < minValue) {
      return 'Harga minimal ${minValue.toStringAsFixed(0)}';
    }
    
    return null;
  }
  
  /// Barcode/SKU validation
  static String? barcode(String? value, {bool required = false}) {
    if (value == null || value.isEmpty) {
      if (required) {
        return 'Barcode/SKU tidak boleh kosong';
      }
      return null; // Barcode is optional
    }
    
    // Barcode should be alphanumeric and reasonable length
    if (value.length > 100) {
      return 'Barcode/SKU terlalu panjang (maksimal 100 karakter)';
    }
    
    return null;
  }
  
  /// Name validation
  static String? name(String? value, {int minLength = 1, int maxLength = 200}) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama tidak boleh kosong';
    }
    
    if (value.trim().length < minLength) {
      return 'Nama minimal $minLength karakter';
    }
    
    if (value.length > maxLength) {
      return 'Nama maksimal $maxLength karakter';
    }
    
    return null;
  }
  
  /// Phone number validation (Indonesian format)
  static String? phoneNumber(String? value, {bool required = false}) {
    if (value == null || value.isEmpty) {
      if (required) {
        return 'Nomor telepon tidak boleh kosong';
      }
      return null;
    }
    
    // Remove spaces and dashes
    final cleaned = value.replaceAll(RegExp(r'[\s-]'), '');
    
    // Check if it's numeric
    if (!RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
      return 'Nomor telepon harus berupa angka';
    }
    
    // Check length (Indonesian phone numbers are typically 10-13 digits)
    if (cleaned.length < 10 || cleaned.length > 13) {
      return 'Nomor telepon tidak valid';
    }
    
    return null;
  }
  
  /// Combine multiple validators
  static String? Function(String?) combine(List<String? Function(String?)> validators) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) {
          return error;
        }
      }
      return null;
    };
  }
}

