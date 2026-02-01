import 'dart:typed_data';
import 'package:admin_app/config/firebase_config.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Storage service for handling file uploads and downloads
class FirebaseStorageService {
  static final FirebaseStorageService _instance =
      FirebaseStorageService._internal();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  static const String _craftsmansFolder = 'craftsmen/';
  static const String _companiesFolder = 'companies/';
  static const String _categoriesFolder = 'categories/';
  static const String _productsFolder = 'products/';

  factory FirebaseStorageService() {
    return _instance;
  }

  FirebaseStorageService._internal();

  /// Upload product photo to Firebase Storage
  ///
  /// Returns URL of uploaded image
  /// Throws [Exception] if upload fails
  Future<String> uploadProductPhoto({
    required String productId,
    required int photoIndex,
    required Uint8List imageData,
  }) async {
    try {
      final ref =
          _storage.ref().child('products/$productId/photo_$photoIndex.jpg');
      // final storageRef = FirebaseStorage.instance.ref();
      // final imageRef = storageRef.child('${_craftsmansFolder}$craftsmanId/profile.jpg');
      // final uploadTask = imageRef.putFile(File(filePath));
      // final snapshot = await uploadTask;
      // return await snapshot.ref.getDownloadURL();

      // For MVP, return a mock URL
      return 'https://storage.googleapis.com/${FirebaseConfig.getStorageBucket()}/${_productsFolder}$productId/photo_$photoIndex.jpg';
    } catch (e) {
      throw Exception('Failed to upload craftsman image: $e');
    }
  }

  /// Upload company logo to Firebase Storage
  ///
  /// Returns URL of uploaded logo
  /// Throws [Exception] if upload fails
  static Future<String> uploadCompanyLogo({
    required String companyId,
    required String filePath,
  }) async {
    try {
      // For MVP, return a mock URL
      return 'https://storage.googleapis.com/${FirebaseConfig.getStorageBucket()}/$_companiesFolder$companyId/logo.png';
    } catch (e) {
      throw Exception('Failed to upload company logo: $e');
    }
  }

  /// Upload category banner image to Firebase Storage
  ///
  /// Returns URL of uploaded image
  /// Throws [Exception] if upload fails
  static Future<String> uploadCategoryBanner({
    required String categoryId,
    required String filePath,
  }) async {
    try {
      // For MVP, return a mock URL
      return 'https://storage.googleapis.com/${FirebaseConfig.getStorageBucket()}/$_categoriesFolder$categoryId/banner.jpg';
    } catch (e) {
      throw Exception('Failed to upload category banner: $e');
    }
  }

  /// Upload multiple product photos to Firebase Storage
  ///
  /// Returns list of URLs in order
  /// Throws [Exception] if upload fails
  static Future<List<String>> uploadProductPhotos({
    required String productId,
    required List<String> filePaths,
  }) async {
    try {
      final urls = <String>[];

      for (int i = 0; i < filePaths.length; i++) {
        // Simulated upload - in production, use firebase_storage package
        // final storageRef = FirebaseStorage.instance.ref();
        // final photoRef = storageRef.child('${_productsFolder}$productId/photo_$i.jpg');
        // final uploadTask = photoRef.putFile(File(filePaths[i]));
        // final snapshot = await uploadTask;
        // urls.add(await snapshot.ref.getDownloadURL());

        // For MVP, return mock URLs
        urls.add(
            'https://storage.googleapis.com/${FirebaseConfig.getStorageBucket()}/$_productsFolder$productId/photo_$i.jpg');
      }

      return urls;
    } catch (e) {
      throw Exception('Failed to upload product photos: $e');
    }
  }

  /// Delete photo from Firebase Storage
  ///
  /// Throws [Exception] if deletion fails
  static Future<void> deletePhoto(String photoUrl) async {
    try {
      // In production, parse URL and delete from Firebase Storage
      // final storageRef = FirebaseStorage.instance.refFromURL(photoUrl);
      // await storageRef.delete();
    } catch (e) {
      throw Exception('Failed to delete photo: $e');
    }
  }

  /// Reorder photos by moving photo from oldIndex to newIndex
  ///
  /// Returns new list with reordered photos
  static List<String> reorderPhotos({
    required List<String> photoUrls,
    required int oldIndex,
    required int newIndex,
  }) {
    final newList = List<String>.from(photoUrls);
    final item = newList.removeAt(oldIndex);
    newList.insert(newIndex, item);
    return newList;
  }

  /// Validate image file size
  ///
  /// Returns true if file size is within limits
  static bool isValidImageSize({
    required int fileSizeInBytes,
    int maxSizeInBytes = 5 * 1024 * 1024, // 5 MB default
  }) {
    return fileSizeInBytes <= maxSizeInBytes;
  }

  /// Get bucket path for a resource type
  static String getBucketPath(String resourceType, String resourceId) {
    switch (resourceType) {
      case 'craftsman':
        return '$_craftsmansFolder$resourceId/';
      case 'company':
        return '$_companiesFolder$resourceId/';
      case 'category':
        return '$_categoriesFolder$resourceId/';
      case 'product':
        return '$_productsFolder$resourceId/';
      default:
        return '';
    }
  }
}
