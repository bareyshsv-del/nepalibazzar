import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/back_button_header.dart';
import '../services/api_service.dart';
import '../models/category_model.dart';

import 'dart:async';
import 'dart:typed_data';

// Provider for fetching categories
final categoriesListProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  try {
    return await apiService.getCategories();
  } catch (e) {
    print('Error fetching categories: $e');
    return [];
  }
});

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  late TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddCategoryDialog() {
    // Navigate to the category creation page
    context.go('/admin/categories/new');
  }

  Future<void> _uploadCategoryImage(
      String categoryId, String categoryName) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return; // User cancelled
      }

      final file = result.files.first;

      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading image...')),
        );
      }

      final apiService = await ref.read(apiServiceProvider.future);

      // For web: use bytes, for native: use file path
      if (kIsWeb && file.bytes != null) {
        await apiService.uploadCategoryImageWeb(
            categoryId, file.name, file.bytes!.toList());
      } else if (file.path != null) {
        await apiService.uploadCategoryImage(categoryId, file.path!);
      } else {
        throw Exception('No file data available');
      }

      // Wait a moment for backend to process
      await Future.delayed(Duration(milliseconds: 500));

      // Refresh categories after upload
      ref.invalidate(categoriesListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image uploaded successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading image: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _handleDeleteCategory(String categoryId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Category'),
        content: Text('Are you sure you want to delete this category?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Call category service to delete
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Category deleted successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  List<CategoryHierarchyNode> _buildCategoryHierarchy(
    List<Map<String, dynamic>> flatCategories,
  ) {
    final categoryMap = <String, CategoryHierarchyNode>{};
    final childrenMap = <String, List<CategoryHierarchyNode>>{};

    // Create nodes for all categories (initially without children)
    for (var cat in flatCategories) {
      final id = cat['id'] as String;
      categoryMap[id] = CategoryHierarchyNode(
        id: id,
        name: cat['name'] ?? '',
        slug: cat['slug'] ?? '',
        level: cat['level'] ?? 1,
        isActive: cat['is_active'] ?? true,
        displayOrder: cat['display_order'] ?? 0,
        description: cat['description'],
        iconName: cat['icon_name'],
        fullPath: cat['full_path'] ?? '',
        depth: cat['level'] ?? 1,
        children: [],
        createdAt: cat['created_at'] != null
            ? DateTime.parse(cat['created_at'] as String)
            : DateTime.now(),
        updatedAt: cat['updated_at'] != null
            ? DateTime.parse(cat['updated_at'] as String)
            : DateTime.now(),
      );
      childrenMap[id] = [];
    }

    // Build parent-child relationships
    final topLevelIds = <String>{};
    for (var cat in flatCategories) {
      final id = cat['id'] as String;
      // Check multiple possible field names from backend
      final parentId = cat['parent_category_id'] ??
          cat['parent_id'] ??
          cat['parentCategoryID'];

      if (parentId == null) {
        topLevelIds.add(id);
      } else if (categoryMap.containsKey(parentId)) {
        final childNode = categoryMap[id]!;
        childrenMap[parentId]!.add(childNode);
        print(
            '🔗 Linked child ${childNode.name} (L${childNode.level}) to parent ${categoryMap[parentId]!.name}');
      } else {
        print(
            '⚠️ Parent $parentId not found for category $id (${cat['name']})');
      }
    }

    // Rebuild nodes with children
    for (var entry in childrenMap.entries) {
      final id = entry.key;
      final children = entry.value;
      if (children.isNotEmpty) {
        categoryMap[id] = categoryMap[id]!.copyWith(children: children);
      }
    }

    // Collect top-level nodes
    final topLevel = topLevelIds.map((id) => categoryMap[id]!).toList();

    // Sort alphabetically at all levels
    topLevel.sort((a, b) => a.name.compareTo(b.name));
    for (var node in topLevel) {
      if (node.hasChildren && node.children != null) {
        _sortCategoryChildren(node);
      }
    }

    print('📊 Total categories: ${flatCategories.length}');
    print('📊 Top-level categories: ${topLevel.length}');
    for (var top in topLevel) {
      print(
          '  ├─ ${top.name} (${top.hasChildren ? top.children!.length : 0} children)');
    }

    return topLevel;
  }

  void _sortCategoryChildren(CategoryHierarchyNode node) {
    if (node.children == null || node.children!.isEmpty) return;
    final sortedChildren = List<CategoryHierarchyNode>.from(node.children!);
    sortedChildren.sort((a, b) => a.name.compareTo(b.name));
    // Recursively sort children of children
    for (var child in sortedChildren) {
      _sortCategoryChildren(child);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesListProvider);

    return AdminScaffold(
      title: 'Categories',
      currentRoute: '/admin/categories',
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with back button
            BackButtonHeader(
              title: 'Categories',
              showBackButton: true,
            ),
            SizedBox(height: 16),
            // Search and add button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search categories...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _showAddCategoryDialog,
                  icon: Icon(Icons.add),
                  label: Text('Add Category'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),

            // Categories List - Hierarchical View
            Expanded(
              child: categoriesAsync.when(
                loading: () => Center(
                  child: CircularProgressIndicator(),
                ),
                error: (err, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Error loading categories',
                        style: AppTypography.bodyMedium,
                      ),
                      SizedBox(height: 4),
                      Text(
                        err.toString(),
                        style: AppTypography.bodySmall?.copyWith(
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                data: (categories) {
                  // Convert flat list to hierarchical structure
                  List<CategoryHierarchyNode> hierarchyNodes =
                      _buildCategoryHierarchy(categories);

                  // Create a map of category ID to image URL for quick lookup
                  final imageUrlMap = <String, String?>{};
                  for (var cat in categories) {
                    imageUrlMap[cat['id']] =
                        cat['image_url'] ?? cat['imageURL'];
                  }

                  // Apply search filter
                  if (_searchQuery.isNotEmpty) {
                    hierarchyNodes = hierarchyNodes
                        .where((c) => c.name
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()))
                        .toList();
                  }

                  if (hierarchyNodes.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 48,
                            color: Colors.grey.shade300,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No categories found',
                            style: AppTypography.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    child: Column(
                      children: hierarchyNodes
                          .map((node) => _CategoryExpandableCard(
                                node: node,
                                imageUrl: imageUrlMap[node.id],
                                imageUrlMap: imageUrlMap,
                                onEdit: (category) {
                                  context.go(
                                    '/admin/categories/${category.id}',
                                  );
                                },
                                onImageUpload: (categoryId, categoryName) {
                                  _uploadCategoryImage(
                                      categoryId, categoryName);
                                },
                              ))
                          .toList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, Map<String, dynamic> category,
      List<Map<String, dynamic>> allCategories) {
    final children = allCategories
        .where((c) =>
            c['parent_id'] == category['id'] ||
            c['parentCategoryID'] == category['id'])
        .toList();

    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image placeholder/area
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                Container(
                  color: Colors.grey.shade200,
                  child: (category['image_url'] ?? category['imageURL']) != null
                      ? Image.network(
                          _getFullImageUrl((category['image_url'] ??
                              category['imageURL']) as String),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.broken_image,
                                    color: Colors.grey.shade400,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Image error',
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported,
                                color: Colors.grey.shade400,
                                size: 32,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No image',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                // Upload button overlay (always visible)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black54,
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _uploadCategoryImage(
                          category['id'] as String,
                          category['name'] as String,
                        );
                      },
                      icon: Icon(Icons.cloud_upload, size: 14),
                      label: Text(
                        (category['image_url'] ?? category['imageURL']) != null
                            ? 'Change Image'
                            : 'Upload Image',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        textStyle: TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Category info
          Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category['name']?.toString() ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${children.length} subcategories',
                    style: AppTypography.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, size: 16),
                        onPressed: () {
                          context.go(
                            '/admin/categories/${category['id']}/edit',
                          );
                        },
                        constraints:
                            BoxConstraints(minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, size: 16, color: Colors.red),
                        onPressed: () {
                          _handleDeleteCategory(
                              category['id']?.toString() ?? '');
                        },
                        constraints:
                            BoxConstraints(minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getFullImageUrl(String imageUrl) {
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    return 'http://127.0.0.1:8081$imageUrl';
  }
}

/// Expandable category card with image thumbnail
class _CategoryExpandableCard extends StatefulWidget {
  final CategoryHierarchyNode node;
  final Function(CategoryHierarchyNode) onEdit;
  final Function(String, String) onImageUpload;
  final String? imageUrl;
  final Map<String, String?>? imageUrlMap;

  const _CategoryExpandableCard({
    required this.node,
    required this.onEdit,
    required this.onImageUpload,
    this.imageUrl,
    this.imageUrlMap,
  });

  @override
  State<_CategoryExpandableCard> createState() =>
      _CategoryExpandableCardState();
}

class _CategoryExpandableCardState extends State<_CategoryExpandableCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasChildren = widget.node.hasChildren;
    final isInactive = !widget.node.isActive;

    print(
        '🎨 Building card for ${widget.node.name}: hasChildren=$hasChildren, childCount=${widget.node.children?.length ?? 0}');

    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(
            horizontal: 0,
            vertical: 8,
          ),
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isInactive
                    ? Colors.grey.shade300
                    : AppColors.primary.withOpacity(0.2),
                width: 1,
              ),
            ),
            color: isInactive ? Colors.grey.shade50 : Colors.white,
            child: Column(
              children: [
                // Main tile with thumbnail, name, description
                InkWell(
                  onTap: () {
                    setState(() => _isExpanded = !_isExpanded);
                  },
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      children: [
                        // Thumbnail with image
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: AppColors.primary.withOpacity(0.1),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                          child: widget.imageUrl != null &&
                                  widget.imageUrl!.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    widget.imageUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Icon(
                                          _getCategoryIcon(
                                              widget.node.iconName),
                                          size: 40,
                                          color: AppColors.primary,
                                        ),
                                      );
                                    },
                                  ),
                                )
                              : Center(
                                  child: Icon(
                                    _getCategoryIcon(widget.node.iconName),
                                    size: 40,
                                    color: AppColors.primary,
                                  ),
                                ),
                        ),
                        SizedBox(width: 16),
                        // Name and description
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  // Status indicator
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isInactive
                                          ? Colors.grey
                                          : Colors.green,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  // Category name
                                  Expanded(
                                    child: Text(
                                      widget.node.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: isInactive
                                            ? Colors.grey.shade600
                                            : Colors.black87,
                                        decoration: isInactive
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // Level badge
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'L${widget.node.level}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              // Description (one line)
                              Text(
                                widget.node.description ?? 'No description',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                  height: 1.4,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12),
                        // Expand/collapse button
                        if (hasChildren)
                          Icon(
                            _isExpanded ? Icons.expand_less : Icons.expand_more,
                            color: AppColors.primary,
                          )
                        else
                          Icon(Icons.label_outline,
                              size: 20, color: Colors.grey.shade400),
                      ],
                    ),
                  ),
                ),
                // Expanded details section
                if (_isExpanded) ...[
                  Divider(height: 1, color: Colors.grey.shade200),
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Full path
                        _DetailRow(
                          label: 'Full Path',
                          value: widget.node.fullPath,
                        ),
                        SizedBox(height: 12),
                        // Display order
                        _DetailRow(
                          label: 'Display Order',
                          value: widget.node.displayOrder.toString(),
                        ),
                        SizedBox(height: 12),
                        // Created/Updated dates
                        _DetailRow(
                          label: 'Created',
                          value: _formatDate(widget.node.createdAt),
                        ),
                        SizedBox(height: 12),
                        _DetailRow(
                          label: 'Updated',
                          value: _formatDate(widget.node.updatedAt),
                        ),
                        // Children categories
                        if (hasChildren) ...[
                          SizedBox(height: 16),
                          Text(
                            'Child Categories (${widget.node.children!.length})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: widget.node.children!
                                  .map((child) => _CategoryBadge(
                                        name: child.name,
                                        level: child.level,
                                      ))
                                  .toList(),
                            ),
                          ),
                        ],
                        // Action buttons
                        SizedBox(height: 16),
                        Divider(height: 1, color: Colors.grey.shade200),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => widget.onEdit(widget.node),
                              icon: Icon(Icons.edit, size: 16),
                              label: Text('Edit'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                widget.onImageUpload(
                                  widget.node.id,
                                  widget.node.name,
                                );
                              },
                              icon: Icon(Icons.image, size: 16),
                              label: Text('Upload Image'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                            ),
                            if (!hasChildren) ...[
                              SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () {
                                  // Handle delete
                                },
                                icon: Icon(Icons.delete, size: 16),
                                label: Text('Deactivate'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade500,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        // Children nodes
        if (_isExpanded && hasChildren)
          Padding(
            padding: EdgeInsets.only(left: 24),
            child: Column(
              children: widget.node.children!
                  .map((child) => _CategoryExpandableCard(
                        node: child,
                        imageUrl: widget.imageUrlMap?[child.id],
                        imageUrlMap: widget.imageUrlMap,
                        onEdit: widget.onEdit,
                        onImageUpload: widget.onImageUpload,
                      ))
                  .toList(),
            ),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  IconData _getCategoryIcon(String? iconName) {
    switch (iconName?.toLowerCase()) {
      case 'textiles':
        return Icons.checkroom;
      case 'handicrafts':
        return Icons.palette;
      case 'decor':
        return Icons.home;
      case 'jewelry':
        return Icons.diamond;
      case 'food':
        return Icons.restaurant;
      case 'books':
        return Icons.book;
      case 'beauty':
        return Icons.spa;
      case 'music':
        return Icons.music_note;
      case 'toys':
        return Icons.toys;
      case 'plants':
        return Icons.eco;
      default:
        return Icons.category;
    }
  }
}

/// Detail row for category info
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}

/// Category badge for displaying children
class _CategoryBadge extends StatelessWidget {
  final String name;
  final int level;

  const _CategoryBadge({
    required this.name,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: EdgeInsets.only(right: 8, bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.label,
            size: 12,
            color: AppColors.primary,
          ),
          SizedBox(width: 6),
          Text(
            name,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: 6),
          Text(
            'L$level',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
