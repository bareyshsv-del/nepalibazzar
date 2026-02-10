import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import 'admin_auth_service.dart';

/// Category service for API communication
class CategoryService {
  final Dio _dio;

  const CategoryService(this._dio);

  /// Fetch the full category tree
  Future<List<CategoryHierarchyNode>> getCategoryTree() async {
    try {
      final response = await _dio.get('/categories/tree');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data
            .map((item) =>
                CategoryHierarchyNode.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load category tree');
      }
    } on DioException catch (e) {
      throw Exception('Error fetching category tree: ${e.message}');
    }
  }

  /// Get category tree for admin (admin-protected endpoint)
  Future<List<CategoryHierarchyNode>> getAdminCategoryTree() async {
    try {
      final response = await _dio.get('/admin/categories/tree');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data
            .map((item) =>
                CategoryHierarchyNode.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load admin category tree');
      }
    } on DioException catch (e) {
      throw Exception('Error fetching admin category tree: ${e.message}');
    }
  }

  /// Create a new category (admin only)
  Future<Category> createCategory({
    required String name,
    String? parentCategoryId,
    int displayOrder = 0,
    String? description,
    String? iconName,
  }) async {
    try {
      final response = await _dio.post(
        '/admin/categories',
        data: {
          'name': name,
          'parent_category_id': parentCategoryId,
          'display_order': displayOrder,
          'description': description,
          'icon_name': iconName,
        },
      );

      if (response.statusCode == 201) {
        return Category.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to create category');
      }
    } on DioException catch (e) {
      throw Exception(
          'Error creating category: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  /// Update a category (admin only)
  Future<Category> updateCategory(
    String categoryId, {
    String? name,
    String? description,
    String? iconName,
    bool? isActive,
    int? displayOrder,
  }) async {
    try {
      final response = await _dio.put(
        '/admin/categories/$categoryId',
        data: {
          if (name != null) 'name': name,
          if (description != null) 'description': description,
          if (iconName != null) 'icon_name': iconName,
          if (isActive != null) 'is_active': isActive,
          if (displayOrder != null) 'display_order': displayOrder,
        },
      );

      if (response.statusCode == 200) {
        return Category.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update category');
      }
    } on DioException catch (e) {
      throw Exception(
          'Error updating category: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  /// Deactivate a category (admin only)
  Future<void> deactivateCategory(
    String categoryId, {
    String? reason,
  }) async {
    try {
      final response = await _dio.delete(
        '/admin/categories/$categoryId',
        queryParameters: {
          if (reason != null) 'reason': reason,
        },
      );

      if (response.statusCode != 204) {
        throw Exception('Failed to deactivate category');
      }
    } on DioException catch (e) {
      throw Exception(
          'Error deactivating category: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  /// Reorder categories (admin only)
  Future<void> reorderCategory(
    String categoryId,
    int newDisplayOrder,
  ) async {
    try {
      final response = await _dio.post(
        '/admin/categories/$categoryId/reorder',
        queryParameters: {'order': newDisplayOrder},
      );

      if (response.statusCode != 204) {
        throw Exception('Failed to reorder category');
      }
    } on DioException catch (e) {
      throw Exception('Error reordering category: ${e.message}');
    }
  }

  /// Preview impact of deactivating a category (admin only)
  Future<CategoryImpactPreview> previewCategoryImpact(String categoryId) async {
    try {
      final response = await _dio.get('/admin/categories/$categoryId/impact');

      if (response.statusCode == 200) {
        return CategoryImpactPreview.fromJson(
            response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch category impact');
      }
    } on DioException catch (e) {
      throw Exception('Error fetching category impact: ${e.message}');
    }
  }

  /// Delete a category (admin only)
  Future<void> deleteCategory(String categoryId) async {
    try {
      final response = await _dio.delete('/admin/categories/$categoryId');

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete category');
      }
    } on DioException catch (e) {
      throw Exception('Error deleting category: ${e.message}');
    }
  }
}

// ============================================================================
// RIVERPOD PROVIDERS
// ============================================================================

/// Provider for category service
final categoryServiceProvider = FutureProvider<CategoryService>((ref) async {
  final dio = await ref.watch(dioProvider.future);
  return CategoryService(dio);
});

/// Provider for the full category tree (public)
final categoryTreeProvider =
    FutureProvider<List<CategoryHierarchyNode>>((ref) async {
  final service = await ref.watch(categoryServiceProvider.future);
  return service.getCategoryTree();
});

/// Provider for admin category tree (protected)
final adminCategoryTreeProvider =
    FutureProvider<List<CategoryHierarchyNode>>((ref) async {
  final service = await ref.watch(categoryServiceProvider.future);
  return service.getAdminCategoryTree();
});

/// Provider for flattened category list for dropdown selection
final flatCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final tree = await ref.watch(adminCategoryTreeProvider.future);
  return _flattenCategoryTree(tree);
});

/// Provider to filter available parent categories (exclude current and descendants)
final availableParentCategoriesProvider =
    FutureProvider.family<List<CategoryHierarchyNode>, String?>(
  (ref, currentCategoryId) async {
    final tree = await ref.watch(adminCategoryTreeProvider.future);

    if (currentCategoryId == null) {
      // Return all top-level categories if creating new
      return tree;
    }

    // Filter out current category and its descendants
    return _filterAvailableParents(tree, currentCategoryId);
  },
);

/// Helper function to flatten category tree
List<Category> _flattenCategoryTree(List<CategoryHierarchyNode> nodes) {
  List<Category> result = [];

  void flatten(CategoryHierarchyNode node) {
    result.add(Category(
      id: node.id,
      name: node.name,
      slug: node.slug,
      parentCategoryId: null,
      level: node.level,
      isActive: node.isActive,
      displayOrder: node.displayOrder,
      description: node.description,
      iconName: node.iconName,
      createdAt: node.createdAt,
      updatedAt: node.updatedAt,
    ));

    if (node.children != null) {
      for (var child in node.children!) {
        flatten(child);
      }
    }
  }

  for (var node in nodes) {
    flatten(node);
  }

  return result;
}

/// Helper function to filter available parent categories
List<CategoryHierarchyNode> _filterAvailableParents(
  List<CategoryHierarchyNode> tree,
  String excludeCategoryId,
) {
  List<CategoryHierarchyNode> result = [];

  for (var node in tree) {
    if (node.id != excludeCategoryId &&
        !_hasDescendant(node, excludeCategoryId)) {
      // Can only be parent if not at max depth
      if (node.depth < 3) {
        result.add(
          node.copyWith(
            children: node.children != null
                ? _filterChildCategories(node.children!, excludeCategoryId)
                : null,
          ),
        );
      }
    }
  }

  return result;
}

/// Helper to filter children
List<CategoryHierarchyNode>? _filterChildCategories(
  List<CategoryHierarchyNode> children,
  String excludeCategoryId,
) {
  return children
      .where((child) =>
          child.id != excludeCategoryId &&
          !_hasDescendant(child, excludeCategoryId))
      .map((child) => child.copyWith(
            children: child.children != null
                ? _filterChildCategories(child.children!, excludeCategoryId)
                : null,
          ))
      .toList();
}

/// Check if a node has a descendant with given ID
bool _hasDescendant(CategoryHierarchyNode node, String targetId) {
  if (node.children == null) return false;

  for (var child in node.children!) {
    if (child.id == targetId) return true;
    if (_hasDescendant(child, targetId)) return true;
  }

  return false;
}

// TODO: Need to import dioProvider from admin_auth_service
// final dioProvider = FutureProvider<Dio>((ref) async {
//   // Dio client with auth interceptor
// });
