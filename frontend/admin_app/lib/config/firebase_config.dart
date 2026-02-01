/// Firebase multi-environment configuration
class FirebaseConfig {
  /// Environment constants
  static const String development = 'development';
  static const String testing = 'testing';
  static const String production = 'production';

  /// Read from environment at compile time:
  /// flutter run --dart-define=ENVIRONMENT=production
  static const String environment =
      String.fromEnvironment('ENVIRONMENT', defaultValue: development);

  /// Get Firebase configuration for current environment
  static Map<String, dynamic> getConfig() {
    switch (environment) {
      case testing:
        return _testingConfig;
      case production:
        return _productionConfig;
      case development:
      default:
        return _developmentConfig;
    }
  }

  /// Development Firebase project credentials
  static const Map<String, dynamic> _developmentConfig = {
    'apiKey': 'AIzaSyDevelopmentKeyHere',
    'projectId': 'nepalibazzar-yorleek-dev',
    'storageBucket': 'nepalibazzar-yorleek-dev.appspot.com',
    'databaseURL': 'https://nepalibazzar-yorleek-dev.firebaseio.com',
  };

  /// Testing Firebase project credentials
  static const Map<String, dynamic> _testingConfig = {
    'apiKey': 'AIzaSyTestingKeyHere',
    'projectId': 'nepalibazzar-yorleek-test',
    'storageBucket': 'nepalibazzar-yorleek-test.appspot.com',
    'databaseURL': 'https://nepalibazzar-yorleek-test.firebaseio.com',
  };

  /// Production Firebase project credentials
  static const Map<String, dynamic> _productionConfig = {
    'apiKey': 'AIzaSyProductionKeyHere',
    'projectId': 'nepalibazzar-yorleek-prod',
    'storageBucket': 'nepalibazzar-yorleek-prod.appspot.com',
    'databaseURL': 'https://nepalibazzar-yorleek-prod.firebaseio.com',
  };

  /// Get storage bucket URL for upload path
  static String getStorageBucket() => getConfig()['storageBucket'];

  /// Get project ID
  static String getProjectId() => getConfig()['projectId'];

  /// Get Firebase Storage root path for uploads
  static String getStorageRoot() => 'gs://${getStorageBucket()}';

  /// Get current environment name
  static String getEnvironmentName() => environment;

  /// Check if running in development environment
  static bool isDevelopment() => environment == development;

  /// Check if running in production environment
  static bool isProduction() => environment == production;
}
