import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

// Provider for fetching a single category
final categoryDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>(
        (ref, categoryId) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.getCategory(categoryId);
});

// Provider for fetching all categories (for parent selection)
final allCategoriesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.getCategories();
});

class CategoryCreateEditPage extends ConsumerStatefulWidget {
  final String? categoryId;

  const CategoryCreateEditPage({
    Key? key,
    this.categoryId,
  }) : super(key: key);

  @override
  ConsumerState<CategoryCreateEditPage> createState() =>
      _CategoryCreateEditPageState();
}

class _CategoryCreateEditPageState
    extends ConsumerState<CategoryCreateEditPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _slugController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;
  int _selectedLevel = 1;
  String? _selectedParentId;
  List<Map<String, dynamic>> _flattenedCategories = [];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _slugController.dispose();
    super.dispose();
  }

  // Flatten category tree to get all categories with their levels
  void _flattenCategories(List<Map<String, dynamic>> categories,
      {int parentLevel = 0}) {
    for (final category in categories) {
      final currentLevel = (category['level'] as int?) ?? parentLevel + 1;
      _flattenedCategories.add({
        ...category,
        'displayName':
            '${_getIndentation(currentLevel - 1)}${category['name']}',
      });

      // Add children if they exist
      if (category['children'] is List) {
        _flattenCategories(
          List<Map<String, dynamic>>.from(category['children']),
          parentLevel: currentLevel,
        );
      }
    }
  }

  String _getIndentation(int level) {
    return '  ' * level; // 2 spaces per level
  }

  void _loadCategoryData(Map<String, dynamic> category) {
    _nameController.text = category['name']?.toString() ?? '';
    _descriptionController.text = category['description']?.toString() ?? '';
    _slugController.text = category['slug']?.toString() ?? '';
    _selectedLevel = (category['level'] as int?) ?? 1;
    _selectedParentId = category['parent_category_id'] as String?;
  }

  Future<void> _handleSave() async {
    if (_nameController.text.isEmpty) {
      setState(() => _error = 'Please fill in all required fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apiService = await ref.read(apiServiceProvider.future);

      // Call category service to save category
      await apiService.createCategory(
        name: _nameController.text,
        slug: _slugController.text,
        level: _selectedLevel,
        displayOrder: 0,
        parentId: _selectedParentId,
        description: _descriptionController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Category saved successfully!')),
        );
        context.go('/admin/categories');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.categoryId != null;

    // If editing, fetch the category data
    if (isEditing && !_isInitialized) {
      return ref.watch(categoryDetailProvider(widget.categoryId!)).when(
            loading: () => Scaffold(
              appBar: AppBar(
                title: Text('Edit Category'),
                backgroundColor: AppColors.primary,
              ),
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => Scaffold(
              appBar: AppBar(
                title: Text('Edit Category'),
                backgroundColor: AppColors.primary,
              ),
              body: Center(
                child: Text('Error loading category: $err'),
              ),
            ),
            data: (category) {
              // Load the data into controllers
              if (!_isInitialized) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _loadCategoryData(category);
                  setState(() => _isInitialized = true);
                });
              }
              return _buildForm(isEditing);
            },
          );
    }

    return _buildForm(isEditing);
  }

  Widget _buildForm(bool isEditing) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Category' : 'Create Category'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Parent Category Selection
                ref.watch(allCategoriesProvider).when(
                      loading: () => CircularProgressIndicator(),
                      error: (err, stack) => Text('Error loading categories'),
                      data: (categories) {
                        // Flatten categories tree - only level 1 and 2
                        _flattenedCategories.clear();
                        _flattenCategories(categories);

                        // Filter to only show level 1 and level 2 categories
                        final parentOptions = _flattenedCategories
                            .where((cat) => ((cat['level'] as int?) ?? 1) <= 2)
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Parent Category',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Leave empty for top level (Level 1) categories',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  DropdownButtonFormField<String?>(
                                    decoration: InputDecoration(
                                      hintText: 'Select a parent category...',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                    value: _selectedParentId,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedParentId = value;
                                        // Auto-set level based on parent
                                        if (value == null) {
                                          _selectedLevel = 1;
                                        } else {
                                          final parent =
                                              parentOptions.firstWhere(
                                            (cat) => cat['id'] == value,
                                            orElse: () => {},
                                          );
                                          if (parent.isNotEmpty) {
                                            final parentLevel =
                                                (parent['level'] as int?) ?? 1;
                                            _selectedLevel = parentLevel + 1;
                                          }
                                        }
                                      });
                                    },
                                    items: [
                                      DropdownMenuItem<String?>(
                                        value: null,
                                        child: Text('Top Level (No Parent)'),
                                      ),
                                      ...parentOptions
                                          .map((category) =>
                                              DropdownMenuItem<String>(
                                                value: category['id'] as String,
                                                child: Text(
                                                  category['displayName']
                                                          as String? ??
                                                      category['name']
                                                          as String,
                                                ),
                                              ))
                                          .toList(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12),
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.blue.shade200,
                                ),
                              ),
                              child: Text(
                                'Category Level: $_selectedLevel',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.blue.shade900,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SizedBox(height: 24),
                          ],
                        );
                      },
                    ),

                // Category Name
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Category Name *',
                    hintText: 'Enter category name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  enabled: !_isLoading,
                ),
                SizedBox(height: 16),

                // Slug
                TextField(
                  controller: _slugController,
                  decoration: InputDecoration(
                    labelText: 'Slug',
                    hintText: 'Enter slug (auto-generated)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  enabled: !_isLoading,
                ),
                SizedBox(height: 16),

                // Description
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter category description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 4,
                  enabled: !_isLoading,
                ),
                SizedBox(height: 24),

                // Error message
                if (_error != null)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _error!,
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_error != null) SizedBox(height: 16),

                // Action buttons
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              isEditing ? 'Update Category' : 'Create Category',
                              style: TextStyle(color: Colors.white),
                            ),
                    ),
                    SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => context.go('/admin/categories'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: Text('Cancel'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
