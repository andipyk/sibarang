class ApiConfig {
  // Mock API base URL - akan diganti dengan real API nanti
  static const String baseUrl = 'https://api.sibarang.mock';
  
  // Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String productsEndpoint = '/products';
  static const String transactionsEndpoint = '/transactions';
  static const String syncEndpoint = '/sync';
  
  // Timeout
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

