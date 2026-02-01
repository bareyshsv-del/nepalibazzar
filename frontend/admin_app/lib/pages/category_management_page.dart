import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import '../widgets/category_tree_widget.dart';
import '../widgets/category_analytics_widget.dart';
import '../theme/app_theme.dart';

/// Main category management page
class CategoryManagementPage extends ConsumerStatefulWidget {
  const CategoryManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CategoryManagementPage> createState() =>
      _CategoryManagementPageState();
}

class _CategoryManagementPageState extends ConsumerState<CategoryManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  CategoryHierarchyNode? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryHierarchyProvider);
    final statsAsync = ref.watch(categoryStatisticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Category Management'),
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Tree View'),
            Tab(text: 'Analytics'),
            Tab(text: 'Settings'),
          ],
        ),
      ),
      body: categoriesAsync.when(
        data: (categories) => statsAsync.when(
          data: (stats) => TabBarView(
            controller: _tabController,
            children: [
              // Tree view tab
              _buildTreeViewTab(context, ref, categories),
              // Analytics tab
              _buildAnalyticsTab(categories, stats),
              // Settings tab
              _buildSettingsTab(context, ref),
            ],
          ),
          loading: () => Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error loading stats')),
        ),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading categories')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateCategoryDialog(context, ref),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildTreeViewTab(
    BuildContext context,
    WidgetRef ref,
    List<CategoryHierarchyNode> categories,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),
            // Category tree
            CategoryTreeView(
              categories: categories,
              onCategorySelected: (category) {
                setState(() => _selectedCategory = category);
                _showCategoryDetailDialog(context, ref, category);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab(
    List<CategoryHierarchyNode> categories,
    Map<String, CategoryStatistics> stats,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CategoryAnalyticsDashboard(
              categories: categories,
              categoryStats: stats,
            ),
            SizedBox(height: 24),
            // Health check
            Divider(),
            SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Health Check',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 12),
            CategoryHealthCheckWidget(
              categories: categories,
              stats: stats,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTab(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bulk Operations',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            // Bulk import button
            ElevatedButton.icon(
              onPressed: () => _showBulkImportDialog(context, ref),
              icon: Icon(Icons.upload_file),
              label: Text('Import from CSV'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 48),
              ),
            ),
            SizedBox(height: 12),
            // Bulk export button
            ElevatedButton.icon(
              onPressed: () => _exportCategories(ref),
              icon: Icon(Icons.download),
              label: Text('Export as CSV'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 48),
              ),
            ),
            SizedBox(height: 24),
            Divider(),
            SizedBox(height: 24),
            Text(
              'Danger Zone',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 16),
            // Reset categories
            ElevatedButton.icon(
              onPressed: () => _showResetConfirmation(context, ref),
              icon: Icon(Icons.refresh),
              label: Text('Reset to Default'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 48),
              ),
            ),
            SizedBox(height: 12),
            Text(
              'This will restore the default category structure. All custom categories will be lost.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.red.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateCategoryDialog(BuildContext context, WidgetRef ref) {
    final categories = ref.read(categoryHierarchyProvider).value ?? [];

    showDialog(
      context: context,
      builder: (context) => CategoryCreationDialog(
        availableParents: categories,
        onSave: (name, parentId, description, icon) async {
          try {
            await ref
                .read(categoryServiceProvider)
                .createCategory(
                  name: name,
                  parentId: parentId,
                  description: description,
                  iconName: icon,
                )
                .then((_) {
              ref.invalidate(categoryHierarchyProvider);
              ref.invalidate(categoryStatisticsProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Category created successfully')),
              );
            });
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${e.toString()}')),
            );
          }
        },
      ),
    );
  }

  void _showCategoryDetailDialog(
    BuildContext context,
    WidgetRef ref,
    CategoryHierarchyNode category,
  ) {
    showDialog(
      context: context,
      builder: (context) => CategoryEditDialog(
        category: category,
        availableParents: [],
        onSave: (name, description, icon, isActive) async {
          try {
            await ref
                .read(categoryServiceProvider)
                .updateCategory(
                  categoryId: category.id,
                  name: name,
                  description: description,
                  iconName: icon,
                  isActive: isActive,
                )
                .then((_) {
              ref.invalidate(categoryHierarchyProvider);
              ref.invalidate(categoryStatisticsProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Category updated successfully')),
              );
            });
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${e.toString()}')),
            );
          }
        },
      ),
    );
  }

  void _showBulkImportDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Import Categories'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Upload a CSV file with the following format:'),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'name,parent_name,description,icon_name\n'
                'Electronics,,Electronic devices,electronics\n'
                'Smartphones,Electronics,Mobile phones,smartphone',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement file picker
            },
            child: Text('Choose File'),
          ),
        ],
      ),
    );
  }

  void _exportCategories(WidgetRef ref) {
    final categories = ref.read(categoryHierarchyProvider).value ?? [];
    // TODO: Implement CSV export
  }

  void _showResetConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Categories?'),
        content: Text(
          'This will restore the default category structure. All custom categories will be lost. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref
                    .read(categoryServiceProvider)
                    .resetCategories()
                    .then((_) {
                  Navigator.pop(context);
                  ref.invalidate(categoryHierarchyProvider);
                  ref.invalidate(categoryStatisticsProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Categories reset successfully')),
                  );
                });
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: ${e.toString()}')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

/// Page for assigning products to categories
class ProductCategoryAssignmentPage extends ConsumerStatefulWidget {
  final String productId;

  const ProductCategoryAssignmentPage({
    Key? key,
    required this.productId,
  }) : super(key: key);

  @override
  ConsumerState<ProductCategoryAssignmentPage> createState() =>
      _ProductCategoryAssignmentPageState();
}

class _ProductCategoryAssignmentPageState
    extends ConsumerState<ProductCategoryAssignmentPage> {
  late List<String> _selectedCategories = [];

  @override
  void initState() {
    super.initState();
    _loadProductCategories();
  }

  void _loadProductCategories() async {
    try {
      final categories = await ref
          .read(categoryServiceProvider)
          .getProductCategories(widget.productId);
      setState(() => _selectedCategories = categories);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading categories')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryHierarchyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Assign Categories'),
      ),
      body: categoriesAsync.when(
        data: (categories) => SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info card
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: AppColors.primary),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Select one or more categories for this product. Prefer leaf categories.',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),
                // Category tree
                CategoryTreeView(
                  categories: categories,
                  onCategorySelected: (category) {
                    setState(() {
                      if (_selectedCategories.contains(category.id)) {
                        _selectedCategories.remove(category.id);
                      } else {
                        _selectedCategories.add(category.id);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading categories')),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () async {
            try {
              await ref
                  .read(categoryServiceProvider)
                  .assignProductCategories(
                    productId: widget.productId,
                    categoryIds: _selectedCategories,
                  )
                  .then((_) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Categories assigned successfully')),
                );
              });
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${e.toString()}')),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: Size(double.infinity, 48),
          ),
          child: Text('Save Categories'),
        ),
      ),
    );
  }
}
