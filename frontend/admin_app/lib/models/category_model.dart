import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_model.freezed.dart';
part 'category_model.g.dart';

/// Category model representing product categories with hierarchical structure
@freezed
class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required String slug,
    @JsonKey(name: 'parent_category_id') String? parentCategoryId,
    required int level,
    @JsonKey(name: 'is_active') required bool isActive,
    @JsonKey(name: 'display_order') required int displayOrder,
    String? description,
    @JsonKey(name: 'icon_name') String? iconName,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _Category;

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);

  const Category._();

  /// Check if this is a top-level category
  bool get isTopLevel => parentCategoryId == null;

  /// Display name of category level
  String get levelName {
    switch (level) {
      case 1:
        return 'Main Category';
      case 2:
        return 'Subcategory';
      case 3:
        return 'Sub-subcategory';
      default:
        return 'Category';
    }
  }
}

/// Category hierarchy node with tree structure
@freezed
class CategoryHierarchyNode with _$CategoryHierarchyNode {
  const factory CategoryHierarchyNode({
    required String id,
    required String name,
    required String slug,
    required int level,
    @JsonKey(name: 'is_active') required bool isActive,
    @JsonKey(name: 'display_order') required int displayOrder,
    String? description,
    @JsonKey(name: 'icon_name') String? iconName,
    @JsonKey(name: 'full_path') required String fullPath,
    required int depth,
    List<CategoryHierarchyNode>? children,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _CategoryHierarchyNode;

  factory CategoryHierarchyNode.fromJson(Map<String, dynamic> json) =>
      _$CategoryHierarchyNodeFromJson(json);

  const CategoryHierarchyNode._();

  /// Get total number of descendant categories
  int get descendantCount {
    if (children == null || children!.isEmpty) return 0;
    int count = children!.length;
    for (var child in children!) {
      count += child.descendantCount;
    }
    return count;
  }

  /// Check if this node has children
  bool get hasChildren => children != null && children!.isNotEmpty;

  /// Get all leaf categories (categories with no children)
  List<CategoryHierarchyNode> getLeafCategories() {
    if (!hasChildren) {
      return [this];
    }
    List<CategoryHierarchyNode> leaves = [];
    for (var child in children!) {
      leaves.addAll(child.getLeafCategories());
    }
    return leaves;
  }
}

/// Category impact preview for deactivation
@freezed
class CategoryImpactPreview with _$CategoryImpactPreview {
  const factory CategoryImpactPreview({
    @JsonKey(name: 'category_id') required String categoryId,
    @JsonKey(name: 'category_name') required String categoryName,
    @JsonKey(name: 'product_count') required int productCount,
    @JsonKey(name: 'affected_products') required List<String> affectedProducts,
    @JsonKey(name: 'can_deactivate') required bool canDeactivate,
  }) = _CategoryImpactPreview;

  factory CategoryImpactPreview.fromJson(Map<String, dynamic> json) =>
      _$CategoryImpactPreviewFromJson(json);
}
