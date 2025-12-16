class ApiConfig {
  //  API Configuration
  static const String baseUrl = 'https://api.escuelajs.co/api/v1/';
  
  // API Endpoints
  static const String products = 'products';
  static const String categories = 'categories';
  static const String users = 'users';
  
  // Headers
  static Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
    };
  }
}