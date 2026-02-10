import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/back_button_header.dart';
import '../services/api_service.dart';

// Provider for fetching products
final productsListProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  try {
    return await apiService.getProducts();
  } catch (e) {
    print('Error fetching products: $e');
    return [];
  }
});

// Provider for fetching categories
final categoriesMapProvider = FutureProvider<Map<String, String>>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  try {
    final categories = await apiService.getCategories();
    final categoryMap = <String, String>{};
    for (var cat in categories) {
      final id = cat['id']?.toString();
      final name = cat['name']?.toString();
      if (id != null && name != null) {
        categoryMap[id] = name;
      }
    }
    return categoryMap;
  } catch (e) {
    print('Error fetching categories: $e');
    return {};
  }
});

class ProductsListPage extends ConsumerStatefulWidget {
  const ProductsListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ProductsListPage> createState() => _ProductsListPageState();
}

class _ProductsListPageState extends ConsumerState<ProductsListPage> {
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

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsListProvider);
    final categoriesAsync = ref.watch(categoriesMapProvider);

    return AdminScaffold(
      title: 'Products',
      currentRoute: '/admin/products',
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with back button
            BackButtonHeader(
              title: 'Products',
              showBackButton: true,
            ),
            SizedBox(height: 16),
            // Search and action buttons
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
                      hintText: 'Search products...',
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
                  onPressed: () => context.go('/admin/products/create'),
                  icon: Icon(Icons.add),
                  label: Text('Add Product'),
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

            // Products List
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: productsAsync.when(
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
                          'Error loading products',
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
                  data: (products) {
                    return categoriesAsync.when(
                      loading: () => Center(child: CircularProgressIndicator()),
                      error: (err, stack) =>
                          Center(child: Text('Error loading categories')),
                      data: (categoryMap) {
                        // Filter products based on search query
                        final filtered = products
                            .where((p) =>
                                (p['name'] ?? '')
                                    .toString()
                                    .toLowerCase()
                                    .contains(_searchQuery.toLowerCase()) ||
                                (p['description'] ?? '')
                                    .toString()
                                    .toLowerCase()
                                    .contains(_searchQuery.toLowerCase()))
                            .toList();

                        // Sort alphabetically by name
                        filtered.sort((a, b) => (a['name'] ?? '')
                            .toString()
                            .toLowerCase()
                            .compareTo(
                                (b['name'] ?? '').toString().toLowerCase()));

                        if (filtered.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_bag,
                                  size: 48,
                                  color: Colors.grey.shade300,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  _searchQuery.isNotEmpty
                                      ? 'No products found matching "$_searchQuery"'
                                      : 'No products found',
                                  style: AppTypography.bodyMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                if (_searchQuery.isEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(top: 12),
                                    child: Text(
                                      'Click "Add Product" to create your first product',
                                      style: AppTypography.bodySmall?.copyWith(
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }

                        return SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: Table(
                            border: TableBorder(
                              horizontalInside:
                                  BorderSide(color: Colors.grey.shade200),
                            ),
                            columnWidths: {
                              0: FlexColumnWidth(1),
                              1: FlexColumnWidth(2),
                              2: FlexColumnWidth(1.5),
                              3: FlexColumnWidth(1),
                              4: FlexColumnWidth(1),
                              5: FlexColumnWidth(1),
                              6: FlexColumnWidth(1),
                            },
                            children: [
                              // Header row
                              TableRow(
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                ),
                                children: [
                                  _buildHeaderCell('Image'),
                                  _buildHeaderCell('Name'),
                                  _buildHeaderCell('Category'),
                                  _buildHeaderCell('Price'),
                                  _buildHeaderCell('Stock'),
                                  _buildHeaderCell('Status'),
                                  _buildHeaderCell('Actions'),
                                ],
                              ),
                              // Data rows
                              ...filtered.map((product) {
                                // Format price properly
                                final price = product['price'] ??
                                    product['base_price'] ??
                                    0;
                                final priceStr = price is num
                                    ? price.toStringAsFixed(2)
                                    : price.toString();
                                // Get category name from map
                                final categoryId =
                                    product['category']?.toString();
                                final categoryName = categoryId != null &&
                                        categoryMap.containsKey(categoryId)
                                    ? (categoryMap[categoryId] ?? '—')
                                    : (categoryId ?? '—');

                                // Get first media image if available
                                String? thumbnailUrl;
                                if (product['media'] != null &&
                                    product['media'] is List) {
                                  final mediaList = product['media'] as List;
                                  if (mediaList.isNotEmpty) {
                                    final firstMedia = mediaList.first;
                                    if (firstMedia is Map &&
                                        firstMedia.containsKey('url')) {
                                      var url = firstMedia['url']?.toString();
                                      if (url != null && url.isNotEmpty) {
                                        // Convert relative URLs to absolute
                                        if (url.startsWith('/')) {
                                          url = 'http://127.0.0.1:8081$url';
                                        }
                                        thumbnailUrl = url;
                                      }
                                    }
                                  }
                                }

                                return TableRow(
                                  children: [
                                    // Thumbnail
                                    Padding(
                                      padding: EdgeInsets.all(8),
                                      child: thumbnailUrl != null &&
                                              thumbnailUrl.isNotEmpty
                                          ? Container(
                                              constraints: BoxConstraints(
                                                maxWidth: 60,
                                                maxHeight: 60,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                border: Border.all(
                                                  color: Colors.grey.shade300,
                                                ),
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                child: Image.network(
                                                  thumbnailUrl,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                      stackTrace) {
                                                    return Container(
                                                      color:
                                                          Colors.grey.shade200,
                                                      child: Icon(
                                                        Icons
                                                            .image_not_supported,
                                                        size: 24,
                                                        color: Colors
                                                            .grey.shade400,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            )
                                          : Container(
                                              constraints: BoxConstraints(
                                                maxWidth: 60,
                                                maxHeight: 60,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade200,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Icon(
                                                Icons.image,
                                                size: 24,
                                                color: Colors.grey.shade400,
                                              ),
                                            ),
                                    ),
                                    _buildDataCell(
                                        product['name']?.toString() ?? '—'),
                                    _buildDataCell(categoryName),
                                    _buildDataCell(
                                      '\$$priceStr',
                                    ),
                                    _buildDataCell(
                                      (product['stock'] ??
                                              product['quantity'] ??
                                              0)
                                          .toString(),
                                    ),
                                    _buildDataCell(
                                      (product['is_active'] ?? true) == true
                                          ? 'Active'
                                          : 'Inactive',
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.edit, size: 18),
                                            onPressed: () => context.go(
                                              '/admin/products/${product['id']}/edit',
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.delete,
                                                size: 18, color: Colors.red),
                                            onPressed: () {
                                              showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    AlertDialog(
                                                  title:
                                                      Text('Delete Product?'),
                                                  content: Text(
                                                    'Are you sure you want to delete this product?',
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context),
                                                      child: Text('Cancel'),
                                                    ),
                                                    TextButton(
                                                      onPressed: () {
                                                        // TODO: Delete product
                                                        Navigator.pop(context);
                                                      },
                                                      child: Text('Delete',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.red)),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: EdgeInsets.all(12),
      child: Text(
        text,
        style: AppTypography.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Padding(
      padding: EdgeInsets.all(12),
      child: Text(
        text,
        style: AppTypography.bodySmall,
      ),
    );
  }
}
