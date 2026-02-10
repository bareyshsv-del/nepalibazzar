/// API Configuration
/// Centralized configuration for all API endpoints
class ApiConfig {
  // API Base URL - change this to match your backend server
  // Development: http://127.0.0.1:8081
  // Production: https://api.nepalibazzar.com
  static const String baseUrl = 'http://127.0.0.1:8081/api/v1';

  // Alternative: Use environment-based configuration
  // static String get baseUrl {
  //   const String env = String.fromEnvironment('API_ENV', defaultValue: 'dev');
  //   switch (env) {
  //     case 'prod':
  //       return 'https://api.nepalibazzar.com/api/v1';
  //     case 'staging':
  //       return 'https://staging-api.nepalibazzar.com/api/v1';
  //     default:
  //       return 'http://127.0.0.1:8081/api/v1';
  //   }
  // }

  // API Endpoints
  static const String authLoginEndpoint = '/auth/admin/login';
  static const String authSetupSuperAdminEndpoint =
      '/auth/admin/setup-super-admin';
  static const String productsEndpoint = '/admin/products';
  static const String categoriesEndpoint = '/categories';
}
