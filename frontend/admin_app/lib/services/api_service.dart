import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

const String _adminSessionKey = 'admin_session_token';

/// Provides a configured Dio instance for API calls
final apiServiceProvider = FutureProvider<ApiService>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return ApiService(prefs: prefs);
});

class ApiService {
  final Dio _dio;
  final SharedPreferences _prefs;

  ApiService({required SharedPreferences prefs})
      : _prefs = prefs,
        _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: Duration(seconds: 30),
            receiveTimeout: Duration(seconds: 30),
            contentType: 'application/json',
            validateStatus: (status) => status != null && status < 500,
          ),
        ) {
    // Add interceptor for auth headers
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = _prefs.getString(_adminSessionKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          print('📤 API Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          print('❌ API Error: ${error.response?.statusCode}');
          print('   Type: ${error.type}');
          print('   Message: ${error.message}');
          if (error.response?.data != null) {
            print('   Response: ${error.response?.data}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Get categories list (flat list of all categories including nested ones)
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final response = await _dio.get('/admin/categories/list/all');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          print('✅ Categories API response (${data.length} items):');
          if (data.isNotEmpty) {
            print('   First item keys: ${(data[0] as Map).keys}');
            print('   image_url: ${(data[0] as Map)['image_url']}');
          }
          return List<Map<String, dynamic>>.from(data);
        }
        return [];
      }
      throw Exception('Failed to fetch categories: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to fetch categories: ${e.message}');
    }
  }

  /// Get single category by ID
  Future<Map<String, dynamic>> getCategory(String id) async {
    try {
      final response = await _dio.get('/admin/categories/$id');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map) {
          // Handle different response formats
          if (data.containsKey('category')) {
            return Map<String, dynamic>.from(data['category']);
          } else if (data.containsKey('data')) {
            return Map<String, dynamic>.from(data['data']);
          }
          return Map<String, dynamic>.from(data);
        }
        throw Exception('Invalid response format');
      }
      throw Exception('Failed to fetch category: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to fetch category: ${e.message}');
    }
  }

  /// Create a new category
  Future<Map<String, dynamic>> createCategory({
    required String name,
    required String slug,
    required int level,
    required int displayOrder,
    String? parentId,
    String? description,
    String? icon,
  }) async {
    try {
      final request = {
        'name': name,
        'slug': slug,
        'level': level,
        'display_order': displayOrder,
        if (parentId != null) 'parent_id': parentId,
        if (description != null) 'description': description,
        if (icon != null) 'icon': icon,
      };

      final response = await _dio.post('/admin/categories', data: request);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return Map<String, dynamic>.from(response.data);
      }
      throw Exception('Failed to create category: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception(
          'Failed to create category: ${e.response?.data['error'] ?? e.message}');
    }
  }

  /// Update a category
  Future<Map<String, dynamic>> updateCategory({
    required String categoryId,
    required String name,
    required String slug,
    required int displayOrder,
    String? description,
    String? icon,
  }) async {
    try {
      final request = {
        'name': name,
        'slug': slug,
        'display_order': displayOrder,
        if (description != null) 'description': description,
        if (icon != null) 'icon': icon,
      };

      final response =
          await _dio.put('/admin/categories/$categoryId', data: request);
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(response.data);
      }
      throw Exception('Failed to update category: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception(
          'Failed to update category: ${e.response?.data['error'] ?? e.message}');
    }
  }

  /// Delete a category (soft delete)
  Future<void> deleteCategory(String categoryId) async {
    try {
      final response = await _dio.delete('/admin/categories/$categoryId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete category: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to delete category: ${e.message}');
    }
  }

  /// Get products list
  Future<List<Map<String, dynamic>>> getProducts({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/products',
        queryParameters: {'page': page, 'limit': limit},
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map) {
          // Handle different response formats
          if (data.containsKey('products')) {
            return List<Map<String, dynamic>>.from(data['products']);
          } else if (data.containsKey('data')) {
            return List<Map<String, dynamic>>.from(data['data']);
          }
        }
        return [];
      }
      throw Exception('Failed to fetch products: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to fetch products: ${e.message}');
    }
  }

  /// Get single product by ID
  Future<Map<String, dynamic>> getProduct(String id) async {
    try {
      print('📥 getProduct called with ID: $id');
      final response = await _dio.get('/admin/products/$id');
      print('✅ getProduct response status: ${response.statusCode}');
      print('📦 getProduct response data: ${response.data}');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map) {
          // Handle different response formats
          if (data.containsKey('product')) {
            return Map<String, dynamic>.from(data['product']);
          } else if (data.containsKey('data')) {
            return Map<String, dynamic>.from(data['data']);
          }
          return Map<String, dynamic>.from(data);
        }
        throw Exception('Invalid response format');
      }
      throw Exception('Failed to fetch product: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to fetch product: ${e.message}');
    }
  }

  /// Get admin info
  Future<Map<String, dynamic>> getAdminInfo() async {
    try {
      final response = await _dio.get('/admin/profile');
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(response.data);
      }
      throw Exception('Failed to fetch admin info: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to fetch admin info: ${e.message}');
    }
  }

  /// Get health check
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Get products count
  Future<int> getProductsCount() async {
    try {
      final products = await getProducts();
      return products.length;
    } catch (e) {
      return 0;
    }
  }

  /// Get vendors count
  Future<int> getVendorsCount() async {
    try {
      final response = await _dio.get('/admin/vendors');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data.length;
        } else if (data is Map && data.containsKey('vendors')) {
          return (data['vendors'] as List).length;
        }
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  /// Get categories count
  Future<int> getCategoriesCount() async {
    try {
      final categories = await getCategories();
      return categories.length;
    } catch (e) {
      return 0;
    }
  }

  /// Upload image for category
  Future<String> uploadCategoryImage(String categoryId, String filePath) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        '/admin/categories/$categoryId/image',
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('image_url')) {
          return data['image_url'];
        } else if (data is Map && data.containsKey('imageURL')) {
          return data['imageURL'];
        }
        throw Exception('Invalid response format');
      }
      throw Exception('Failed to upload image: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to upload image: ${e.message}');
    }
  }

  // Web-specific image upload method using bytes
  Future<String> uploadCategoryImageWeb(
      String categoryId, String fileName, List<int> fileBytes) async {
    try {
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          fileBytes,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/admin/categories/$categoryId/image',
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('image_url')) {
          return data['image_url'];
        } else if (data is Map && data.containsKey('imageURL')) {
          return data['imageURL'];
        }
        throw Exception('Invalid response format');
      }
      throw Exception('Failed to upload image: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to upload image: ${e.message}');
    }
  }

  /// Upload product image (native platform)
  Future<String> uploadProductImage(String productId, String filePath) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        '/admin/products/$productId/upload',
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        String imageUrl = '';

        // Handle nested data structure
        if (data is Map && data.containsKey('data')) {
          final dataMap = data['data'] as Map;
          if (dataMap.containsKey('image_url')) {
            imageUrl = dataMap['image_url'];
          }
        }
        // Handle direct image_url
        else if (data is Map && data.containsKey('image_url')) {
          imageUrl = data['image_url'];
        }

        if (imageUrl.isEmpty) {
          throw Exception('Invalid response format - no image_url');
        }

        // Convert relative URL to absolute
        if (imageUrl.startsWith('/')) {
          imageUrl = 'http://127.0.0.1:8081$imageUrl';
        }

        print('✅ Product image uploaded: $imageUrl');
        return imageUrl;
      }
      throw Exception('Failed to upload image: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to upload image: ${e.message}');
    }
  }

  /// Upload product image (web platform)
  Future<String> uploadProductImageWeb(
      String productId, String fileName, List<int> fileBytes) async {
    try {
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          fileBytes,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/admin/products/$productId/upload',
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        String imageUrl = '';

        // Handle nested data structure
        if (data is Map && data.containsKey('data')) {
          final dataMap = data['data'] as Map;
          if (dataMap.containsKey('image_url')) {
            imageUrl = dataMap['image_url'];
          }
        }
        // Handle direct image_url
        else if (data is Map && data.containsKey('image_url')) {
          imageUrl = data['image_url'];
        }

        if (imageUrl.isEmpty) {
          throw Exception('Invalid response format - no image_url');
        }

        // Convert relative URL to absolute
        if (imageUrl.startsWith('/')) {
          imageUrl = 'http://127.0.0.1:8081$imageUrl';
        }

        print('✅ Product image uploaded: $imageUrl');
        return imageUrl;
      }
      throw Exception('Failed to upload image: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Failed to upload image: ${e.message}');
    }
  }

  /// Create a new product
  Future<Map<String, dynamic>> createProduct({
    required String name,
    required String description,
    required double price,
    required int stock,
    required String category,
    String ownershipType = 'NB_OWNED',
    String? ownerId,
    String? vendorId,
    String? imageUrl,
    Map<String, String>? attributes,
    List<Map<String, dynamic>>? media,
    List<String>? searchKeywords,
    List<Map<String, dynamic>>? optionGroups,
  }) async {
    try {
      final request = {
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'category': category,
        'ownership_type': ownershipType,
        if (ownerId != null) 'owner_id': ownerId,
        if (vendorId != null) 'vendor_id': vendorId,
        if (imageUrl != null) 'image_url': imageUrl,
        if (attributes != null) 'attributes': attributes,
        if (media != null) 'media': media,
        if (searchKeywords != null && searchKeywords.isNotEmpty)
          'tags': searchKeywords,
        if (optionGroups != null && optionGroups.isNotEmpty)
          'option_groups': optionGroups,
      };

      print(
          '📤 Creating product with request: ${request['option_groups'] != null ? 'HAS option_groups' : 'NO option_groups'}');
      final response = await _dio.post('/admin/products', data: request);
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('data')) {
          final result = Map<String, dynamic>.from(data['data']);
          print(
              '✅ Created product response has option_groups: ${result.containsKey('option_groups')}');
          return result;
        }
        print(
            '✅ Created product response (direct) has option_groups: ${(data as Map).containsKey('option_groups')}');
        return Map<String, dynamic>.from(data);
      }
      throw Exception('Failed to create product: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception(
          'Failed to create product: ${e.response?.data['error'] ?? e.message}');
    }
  }

  /// Update an existing product
  Future<Map<String, dynamic>> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    int? stock,
    String? category,
    String? vendorId,
    String? imageUrl,
    Map<String, String>? attributes,
    List<Map<String, dynamic>>? media,
    List<String>? searchKeywords,
    List<Map<String, dynamic>>? optionGroups,
  }) async {
    try {
      final request = {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (price != null) 'price': price,
        if (stock != null) 'stock': stock,
        if (category != null) 'category': category,
        if (vendorId != null) 'vendor_id': vendorId,
        if (imageUrl != null) 'image_url': imageUrl,
        if (attributes != null) 'attributes': attributes,
        if (media != null) 'media': media,
        if (searchKeywords != null && searchKeywords.isNotEmpty)
          'tags': searchKeywords,
        if (optionGroups != null && optionGroups.isNotEmpty)
          'option_groups': optionGroups,
      };

      print(
          '📤 Updating product with request: ${request['option_groups'] != null ? 'HAS option_groups' : 'NO option_groups'}');
      final response =
          await _dio.put('/admin/products/$productId', data: request);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('data')) {
          final result = Map<String, dynamic>.from(data['data']);
          print(
              '✅ Updated product response has option_groups: ${result.containsKey('option_groups')}');
          return result;
        }
        print(
            '✅ Updated product response (direct) has option_groups: ${(data as Map).containsKey('option_groups')}');
        return Map<String, dynamic>.from(data);
      }
      throw Exception('Failed to update product: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception(
          'Failed to update product: ${e.response?.data['error'] ?? e.message}');
    }
  }

  /// Delete a product
  Future<void> deleteProduct(String productId) async {
    try {
      final response = await _dio.delete('/admin/products/$productId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete product: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to delete product: ${e.message}');
    }
  }

  // ============================================
  // CRAFTSMAN API ENDPOINTS
  // ============================================

  /// Add a new craftsman
  Future<Map<String, dynamic>> addCraftsman({
    required String name,
    String? bio,
    List<String>? specializedIn,
    int? experienceYears,
    List<String>? certifications,
    List<String>? portfolio,
    Map<String, dynamic>? vendorBiography,
  }) async {
    try {
      final request = {
        'name': name,
        if (bio != null) 'bio': bio,
        if (specializedIn != null) 'specialized_in': specializedIn,
        if (experienceYears != null) 'experience_years': experienceYears,
        if (certifications != null) 'certifications': certifications,
        if (portfolio != null) 'portfolio': portfolio,
        if (vendorBiography != null) 'vendor_biography': vendorBiography,
      };

      final response = await _dio.post('/admin/craftsmen', data: request);
      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to add craftsman: ${response.statusCode}');
      }

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to add craftsman: ${e.message}');
    }
  }

  /// Get craftsman by ID
  Future<Map<String, dynamic>> getCraftsman(String craftsmanId) async {
    try {
      final response = await _dio.get('/admin/craftsmen/$craftsmanId');
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch craftsman: ${response.statusCode}');
      }
      if (response.data is Map && response.data['data'] is Map) {
        return response.data['data'] as Map<String, dynamic>;
      }
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to fetch craftsman: ${e.message}');
    }
  }

  /// List all craftsmen
  Future<List<Map<String, dynamic>>> listCraftsmen() async {
    try {
      final response = await _dio.get('/admin/craftsmen');
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch craftsmen: ${response.statusCode}');
      }
      if (response.data is Map &&
          response.data['data'] is Map &&
          response.data['data']['craftsmen'] is List) {
        return List<Map<String, dynamic>>.from(
            response.data['data']['craftsmen']);
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Failed to fetch craftsmen: ${e.message}');
    }
  }

  /// Update craftsman
  Future<Map<String, dynamic>> updateCraftsman(
    String craftsmanId, {
    String? name,
    String? bio,
    List<String>? specializedIn,
    int? experienceYears,
    List<String>? certifications,
    List<String>? portfolio,
    Map<String, dynamic>? vendorBiography,
  }) async {
    try {
      final request = {
        if (name != null) 'name': name,
        if (bio != null) 'bio': bio,
        if (specializedIn != null) 'specialized_in': specializedIn,
        if (experienceYears != null) 'experience_years': experienceYears,
        if (certifications != null) 'certifications': certifications,
        if (portfolio != null) 'portfolio': portfolio,
        if (vendorBiography != null) 'vendor_biography': vendorBiography,
      };

      final response =
          await _dio.put('/admin/craftsmen/$craftsmanId', data: request);
      if (response.statusCode != 200) {
        throw Exception('Failed to update craftsman: ${response.statusCode}');
      }

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to update craftsman: ${e.message}');
    }
  }

  // ============================================
  // COMPANY API ENDPOINTS
  // ============================================

  /// Add a new company
  Future<Map<String, dynamic>> addCompany({
    required String name,
    required String registrationNumber,
    required String businessType,
    required String phoneNumber,
    required String email,
    required String address,
    required String city,
    required String zipCode,
    required String country,
    String? website,
    String? state,
    int? foundedYear,
    int? employeeCount,
    String? description,
    String? logoUrl,
    String? coverImageUrl,
    Map<String, dynamic>? vendorBiography,
  }) async {
    try {
      final request = {
        'name': name,
        'registration_number': registrationNumber,
        'business_type': businessType,
        'phone_number': phoneNumber,
        'email': email,
        'address': address,
        'city': city,
        'zip_code': zipCode,
        'country': country,
        if (website != null) 'website': website,
        if (state != null) 'state': state,
        if (foundedYear != null) 'founded_year': foundedYear,
        if (employeeCount != null) 'employee_count': employeeCount,
        if (description != null) 'description': description,
        if (logoUrl != null) 'logo_url': logoUrl,
        if (coverImageUrl != null) 'cover_image_url': coverImageUrl,
        if (vendorBiography != null) 'vendor_biography': vendorBiography,
      };

      final response = await _dio.post('/admin/companies', data: request);
      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to add company: ${response.statusCode}');
      }

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to add company: ${e.message}');
    }
  }

  /// Get company by ID
  Future<Map<String, dynamic>> getCompany(String companyId) async {
    try {
      final response = await _dio.get('/admin/companies/$companyId');
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch company: ${response.statusCode}');
      }
      if (response.data is Map && response.data['data'] is Map) {
        return response.data['data'] as Map<String, dynamic>;
      }
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to fetch company: ${e.message}');
    }
  }

  /// List all companies
  Future<List<Map<String, dynamic>>> listCompanies() async {
    try {
      final response = await _dio.get('/admin/companies');
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch companies: ${response.statusCode}');
      }
      return List<Map<String, dynamic>>.from(response.data as List);
    } on DioException catch (e) {
      throw Exception('Failed to fetch companies: ${e.message}');
    }
  }

  /// Update company
  Future<Map<String, dynamic>> updateCompany(
    String companyId, {
    String? name,
    String? website,
    String? phoneNumber,
    String? email,
    String? address,
    String? city,
    String? state,
    String? zipCode,
    String? country,
    String? description,
    String? logoUrl,
    String? coverImageUrl,
    Map<String, dynamic>? vendorBiography,
  }) async {
    try {
      final request = {
        if (name != null) 'name': name,
        if (website != null) 'website': website,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (email != null) 'email': email,
        if (address != null) 'address': address,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        if (zipCode != null) 'zip_code': zipCode,
        if (country != null) 'country': country,
        if (description != null) 'description': description,
        if (logoUrl != null) 'logo_url': logoUrl,
        if (coverImageUrl != null) 'cover_image_url': coverImageUrl,
        if (vendorBiography != null) 'vendor_biography': vendorBiography,
      };

      final response =
          await _dio.put('/admin/companies/$companyId', data: request);
      if (response.statusCode != 200) {
        throw Exception('Failed to update company: ${response.statusCode}');
      }

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to update company: ${e.message}');
    }
  }
}
