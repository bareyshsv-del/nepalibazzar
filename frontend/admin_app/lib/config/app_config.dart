/// App configuration constants
class AppConfig {
  // Environment
  static const String appName = 'nepalibazzar-yorleek Admin';
  static const String appVersion = '1.0.0';

  // URLs
  static const String sellerAppUrl = 'https://seller.nepalibazzar-yorleek.com';
  static const String buyerAppUrl = 'https://buyer.nepalibazzar-yorleek.com';
  static const String websiteUrl = 'https://nepalibazzar-yorleek.com';

  // Support
  static const String supportEmail = 'seller-support@nepalibazzar-yorleek.com';
  static const String supportPhone = '+977-1-4123456';
  static const String supportUrl =
      'https://nepalibazzar-yorleek.com/seller-support';

  // Validation
  static const int minProductNameLength = 3;
  static const int maxProductNameLength = 200;
  static const int minProductDescLength = 10;
  static const int maxProductDescLength = 2000;
  static const int maxPhotoCount = 10;

  // Pagination
  static const int itemsPerPage = 20;
  static const int maxCategoryKeywords = 10;
  static const int maxProductDetails = 15;

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration imageUploadTimeout = Duration(minutes: 5);

  // File sizes (in bytes)
  static const int maxImageSize = 5 * 1024 * 1024; // 5 MB
  static const int maxLogoSize = 2 * 1024 * 1024; // 2 MB
  static const int maxProfileImageSize = 3 * 1024 * 1024; // 3 MB
}
