import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import 'products_list_page.dart';

// Provider for fetching a single product
final productDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, productId) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.getProduct(productId);
});

// Provider for fetching categories
final categoriesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.getCategories();
});

// Provider for fetching craftsmen (vendors)
final vendorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.listCraftsmen();
});

class ProductCreateEditPage extends ConsumerStatefulWidget {
  final String? productId;

  const ProductCreateEditPage({
    Key? key,
    this.productId,
  }) : super(key: key);

  @override
  ConsumerState<ProductCreateEditPage> createState() =>
      _ProductCreateEditPageState();
}

class _ProductCreateEditPageState extends ConsumerState<ProductCreateEditPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _metadataController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;
  String? _selectedCategoryId;
  String? _selectedVendorId = 'nepalibazzar-default'; // Default vendor
  Map<String, String> _attributes = {};
  List<Map<String, dynamic>> _media = [];
  List<String> _searchKeywords = [];
  List<Map<String, dynamic>> _optionGroups =
      []; // Selection options (Color, Size, etc.)
  Map<int, TextEditingController> _optionValueControllers =
      {}; // Text controllers for each option group

  @override
  void didUpdateWidget(ProductCreateEditPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset initialization flag if the productId has changed
    if (oldWidget.productId != widget.productId) {
      print(
          '⚠️ ProductID changed from ${oldWidget.productId} to ${widget.productId}');
      setState(() {
        _isInitialized = false;
        _isLoading = false;
        // Clear the forms
        _nameController.clear();
        _descriptionController.clear();
        _priceController.clear();
        _stockController.clear();
        _metadataController.clear();
        _selectedCategoryId = null;
        _selectedVendorId = 'nepalibazzar-default';
        _attributes.clear();
        _media.clear();
        _searchKeywords.clear();
        _optionGroups.clear();
        _optionValueControllers.clear();
      });
      // Fetch the new product data directly
      if (widget.productId != null) {
        Future.microtask(() => _fetchAndLoadProduct());
      }
    }
  }

  // Directly fetch and load product without using providers
  Future<void> _fetchAndLoadProduct() async {
    if (widget.productId == null) {
      print('⚠️ productId is null, cannot fetch');
      return;
    }

    print('📥 Starting fetch for product ID: ${widget.productId}');
    setState(() => _isLoading = true);
    try {
      final apiService = await ref.read(apiServiceProvider.future);
      print('🔗 Got API service, calling getProduct()');
      final product = await apiService.getProduct(widget.productId!);
      print(
          '✅ API Response received: ID=${product['id']}, Name=${product['name']}');
      if (mounted) {
        print('🔄 Updating state with fetched product');
        setState(() {
          _loadProductData(product);
          _isInitialized = true;
          _isLoading = false;
        });
        print('✅ Product loaded into form');
      }
    } catch (e, stack) {
      print('❌ Error fetching product: $e');
      print('Stack trace: $stack');
      if (mounted) {
        setState(() {
          _error = 'Failed to load product: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _metadataController.dispose();
    // Dispose all option value controllers
    _optionValueControllers.values
        .forEach((controller) => controller.dispose());
    super.dispose();
  }

  void _loadProductData(Map<String, dynamic> product) {
    print(
        '💾 _loadProductData called with product: ${product['id']} - ${product['name']}');
    _nameController.text = product['name']?.toString() ?? '';
    _descriptionController.text = product['description']?.toString() ?? '';

    // Handle price - ensure we get the numeric value correctly
    final price = product['price'] ?? product['base_price'];
    if (price != null) {
      if (price is num) {
        _priceController.text = price.toString();
      } else {
        _priceController.text = price.toString();
      }
    }

    // Handle stock - ensure we get the numeric value correctly
    final stock = product['stock'] ?? product['quantity'];
    if (stock != null) {
      if (stock is num) {
        _stockController.text = stock.toInt().toString();
      } else {
        _stockController.text = stock.toString();
      }
    }

    // Load category if available
    if (product['category'] != null) {
      _selectedCategoryId = product['category']?.toString();
    }

    // Load vendor if available, otherwise default to Nepalibazzar
    if (product['vendor_id'] != null) {
      _selectedVendorId = product['vendor_id']?.toString();
    } else {
      _selectedVendorId = 'nepalibazzar-default';
    }

    // Load attributes if available
    if (product['attributes'] != null && product['attributes'] is Map) {
      _attributes = Map<String, String>.from(
        (product['attributes'] as Map).map(
          (k, v) => MapEntry(k.toString(), v.toString()),
        ),
      );
    }

    // Load media if available
    if (product['media'] != null && product['media'] is List) {
      _media = (product['media'] as List).map((item) {
        if (item is Map) {
          // Normalize keys - handle both lowercase and uppercase from backend
          var url = item['url'] ?? item['URL'] ?? '';
          // Convert relative URLs to absolute
          if (url.isNotEmpty && url.startsWith('/')) {
            url = 'http://127.0.0.1:8081$url';
          }
          return {
            'type': item['type'] ?? item['Type'] ?? 'photo',
            'url': url,
            'order': item['order'] ?? item['Order'] ?? 0,
            'caption': item['caption'] ?? item['Caption'],
          };
        }
        return item as Map<String, dynamic>;
      }).toList();
    }

    // Load option groups if available
    if (product['option_groups'] != null && product['option_groups'] is List) {
      print('✅ Found option_groups: ${product['option_groups']}');
      _optionGroups = (product['option_groups'] as List).map((item) {
        if (item is Map) {
          return {
            'name': item['name'] ?? '',
            'values': item['values'] is List
                ? List<String>.from(item['values'] as List)
                : <String>[],
          };
        }
        return item as Map<String, dynamic>;
      }).toList();
      print('✅ Loaded option groups: $_optionGroups');
    } else {
      print('❌ No option_groups found in product data');
    }
  }

  Future<void> _handleSave() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _selectedCategoryId == null) {
      setState(() =>
          _error = 'Please fill in all required fields and select a category');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apiService = await ref.read(apiServiceProvider.future);
      final isEditing = widget.productId != null;

      print('📝 Saving product...');
      print('   Option groups to save: $_optionGroups');

      if (isEditing) {
        // Update existing product
        await apiService.updateProduct(
          productId: widget.productId!,
          name: _nameController.text,
          description: _descriptionController.text,
          price: double.parse(_priceController.text),
          stock: int.tryParse(_stockController.text) ?? 0,
          category: _selectedCategoryId,
          vendorId: _selectedVendorId,
          attributes: _attributes.isNotEmpty ? _attributes : null,
          media: _media.isNotEmpty ? _media : null,
          searchKeywords: _searchKeywords.isNotEmpty ? _searchKeywords : null,
          optionGroups: _optionGroups.isNotEmpty ? _optionGroups : null,
        );
      } else {
        // Create new product
        await apiService.createProduct(
          name: _nameController.text,
          description: _descriptionController.text,
          price: double.parse(_priceController.text),
          stock: int.tryParse(_stockController.text) ?? 0,
          category: _selectedCategoryId!,
          vendorId: _selectedVendorId,
          attributes: _attributes.isNotEmpty ? _attributes : null,
          media: _media.isNotEmpty ? _media : null,
          searchKeywords: _searchKeywords.isNotEmpty ? _searchKeywords : null,
          optionGroups: _optionGroups.isNotEmpty ? _optionGroups : null,
        );
      }

      if (mounted) {
        // Invalidate the products list provider to refresh the list
        ref.invalidate(productsListProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Product saved successfully!')),
        );
        context.go('/admin/products');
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
    final isEditing = widget.productId != null;

    // On first edit load, fetch the product
    if (isEditing &&
        !_isInitialized &&
        !_isLoading &&
        widget.productId != null) {
      print('🔍 First load: fetching product ${widget.productId}');
      Future.microtask(() => _fetchAndLoadProduct());
    }

    // Show loading while fetching product data
    if (isEditing && _isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Edit Product'),
          backgroundColor: AppColors.primary,
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return _buildForm(isEditing);
  }

  Widget _buildForm(bool isEditing) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Create Product'),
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
                // Product Name
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Product Name *',
                    hintText: 'Enter product name',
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
                    hintText: 'Enter product description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 4,
                  enabled: !_isLoading,
                ),
                SizedBox(height: 16),

                // Price
                TextField(
                  controller: _priceController,
                  decoration: InputDecoration(
                    labelText: 'Price *',
                    hintText: 'Enter price',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  enabled: !_isLoading,
                ),
                SizedBox(height: 16),

                // Stock
                TextField(
                  controller: _stockController,
                  decoration: InputDecoration(
                    labelText: 'Stock Quantity',
                    hintText: 'Enter stock quantity',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  enabled: !_isLoading,
                ),
                SizedBox(height: 24),

                // Category Selection *
                Text('Category *', style: AppTypography.labelMedium),
                SizedBox(height: 12),
                ref.watch(categoriesProvider).when(
                      loading: () => CircularProgressIndicator(),
                      error: (err, stack) => Text('Error loading categories'),
                      data: (categories) {
                        // Filter for top-level categories and remove duplicates
                        final topLevelCategories =
                            categories.where((c) => c['level'] == 1).toList();

                        // Deduplicate by ID
                        final uniqueCategories =
                            <String, Map<String, dynamic>>{};
                        for (var category in topLevelCategories) {
                          final id = category['id']?.toString();
                          if (id != null && !uniqueCategories.containsKey(id)) {
                            uniqueCategories[id] = category;
                          }
                        }
                        final deduplicatedCategories =
                            uniqueCategories.values.toList();

                        // If _selectedCategoryId is set but not in the deduped list, try to find it by name
                        String? validCategoryId = _selectedCategoryId;
                        if (_selectedCategoryId != null) {
                          final exists = deduplicatedCategories
                              .any((c) => c['id'] == _selectedCategoryId);
                          if (!exists) {
                            // Try to find by name
                            final byName = deduplicatedCategories.firstWhere(
                              (c) =>
                                  c['name'] == _selectedCategoryId ||
                                  c['name']?.toString() == _selectedCategoryId,
                              orElse: () => {},
                            );
                            if (byName.isNotEmpty) {
                              validCategoryId = byName['id']?.toString();
                            } else {
                              validCategoryId = null;
                            }
                          }
                        }

                        return DropdownButton<String>(
                          value: validCategoryId,
                          hint: Text('Select a category'),
                          isExpanded: true,
                          items: deduplicatedCategories.map((category) {
                            return DropdownMenuItem<String>(
                              value: category['id'] as String,
                              child: Text(
                                  category['name']?.toString() ?? 'Unknown'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedCategoryId = value);
                          },
                        );
                      },
                    ),
                SizedBox(height: 24),

                // Vendor Selection
                Text('Vendor', style: AppTypography.labelMedium),
                SizedBox(height: 12),
                ref.watch(vendorsProvider).when(
                      loading: () => CircularProgressIndicator(),
                      error: (err, stack) => Text('Error loading vendors'),
                      data: (vendors) {
                        // Create vendor list with Nepalibazzar as default option
                        final vendorOptions = [
                          {
                            'id': 'nepalibazzar-default',
                            'name': 'Nepalibazzar (Default)',
                          },
                          ...vendors,
                        ];

                        return DropdownButton<String>(
                          value: _selectedVendorId ?? 'nepalibazzar-default',
                          hint: Text('Select a vendor'),
                          isExpanded: true,
                          items: vendorOptions.map((vendor) {
                            final vendorId = vendor['id']?.toString() ?? '';
                            final vendorName =
                                vendor['name']?.toString() ?? 'Unknown';
                            return DropdownMenuItem<String>(
                              value: vendorId,
                              child: Text(vendorName),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedVendorId = value);
                          },
                        );
                      },
                    ),
                SizedBox(height: 24),

                // Metadata/Search Keywords
                TextField(
                  controller: _metadataController,
                  decoration: InputDecoration(
                    labelText: 'Search Keywords (comma-separated)',
                    hintText: 'e.g., wool, handmade, traditional',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 2,
                  enabled: !_isLoading,
                  onChanged: (value) {
                    setState(() {
                      _searchKeywords = value
                          .split(',')
                          .map((k) => k.trim())
                          .where((k) => k.isNotEmpty)
                          .toList();
                    });
                  },
                ),
                SizedBox(height: 24),

                // Attributes Section
                Text('Product Attributes (Key-Value Pairs)',
                    style: AppTypography.labelMedium),
                SizedBox(height: 12),
                if (_attributes.isNotEmpty)
                  Column(
                    children: _attributes.entries.map((entry) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('${entry.key}: ${entry.value}'),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() => _attributes.remove(entry.key));
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ElevatedButton.icon(
                  onPressed:
                      _isLoading ? null : () => _showAddAttributeDialog(),
                  icon: Icon(Icons.add),
                  label: Text('Add Attribute'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
                SizedBox(height: 24),

                // Selection Options Section (Size, Color, Length, etc.)
                Text('Selection Options (Size, Color, Length, etc.)',
                    style: AppTypography.labelMedium),
                SizedBox(height: 12),
                Text(
                  'Define option groups that customers can select (e.g., Color with values Red/Blue/Green)',
                  style: AppTypography.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 12),
                if (_optionGroups.isNotEmpty)
                  Column(
                    children: _optionGroups.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final group = entry.value;
                      final name = group['name'] as String;
                      final values = group['values'] as List<String>;

                      // Ensure controller exists for this group
                      if (!_optionValueControllers.containsKey(idx)) {
                        _optionValueControllers[idx] = TextEditingController();
                      }
                      final controller = _optionValueControllers[idx]!;

                      return Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    name,
                                    style: AppTypography.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline,
                                        color: Colors.red),
                                    onPressed: () {
                                      setState(() {
                                        _optionGroups.removeAt(idx);
                                        _optionValueControllers.remove(idx);
                                      });
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              if (values.isNotEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      children: values.asMap().entries.map((v) {
                                        final valIdx = v.key;
                                        final value = v.value;
                                        return Chip(
                                          label: Text(value),
                                          onDeleted: () {
                                            setState(() {
                                              _optionGroups[idx]['values']
                                                  .removeAt(valIdx);
                                            });
                                          },
                                        );
                                      }).toList(),
                                    ),
                                    SizedBox(height: 8),
                                  ],
                                ),
                              TextField(
                                controller: controller,
                                decoration: InputDecoration(
                                  labelText: 'Add values (comma-separated)',
                                  hintText: 'e.g., Red, Blue, Green or S, M, L',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  suffixIcon: controller.text.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(Icons.clear),
                                          onPressed: () {
                                            controller.clear();
                                            setState(() {});
                                          },
                                        )
                                      : null,
                                ),
                                onChanged: (value) {
                                  setState(() {}); // Update UI for suffix icon
                                },
                                onSubmitted: (value) {
                                  if (value.isNotEmpty) {
                                    final newValues = value
                                        .split(',')
                                        .map((v) => v.trim())
                                        .where((v) => v.isNotEmpty)
                                        .toList();

                                    setState(() {
                                      // Add only new values (avoid duplicates)
                                      for (var newVal in newValues) {
                                        if (!values.contains(newVal)) {
                                          _optionGroups[idx]['values']
                                              .add(newVal);
                                        }
                                      }
                                      controller.clear();
                                    });
                                  }
                                },
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Press Enter to add values',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ElevatedButton.icon(
                  onPressed:
                      _isLoading ? null : () => _showAddOptionGroupDialog(),
                  icon: Icon(Icons.add),
                  label: Text('Add Selection Option'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
                SizedBox(height: 24),

                // Media Section
                Text('Product Images/Media', style: AppTypography.labelMedium),
                SizedBox(height: 12),
                if (_media.isNotEmpty)
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Uploaded Images (${_media.length})',
                          style: AppTypography.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1,
                          ),
                          itemCount: _media.length,
                          itemBuilder: (context, index) {
                            final item = _media[index];
                            final imageUrl = item['url'] ?? '';
                            final caption =
                                item['caption'] ?? 'Image ${index + 1}';

                            return Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: imageUrl.isNotEmpty
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return Container(
                                                color: Colors.grey.shade200,
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.image_not_supported,
                                                      color:
                                                          Colors.grey.shade400,
                                                    ),
                                                    SizedBox(height: 8),
                                                    Text(
                                                      'Failed to load',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color: Colors
                                                            .grey.shade400,
                                                      ),
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        )
                                      : Container(
                                          color: Colors.grey.shade200,
                                          child: Icon(
                                            Icons.image,
                                            color: Colors.grey.shade400,
                                          ),
                                        ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() => _media.removeAt(index));
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                SizedBox(height: 12),
                // Drag/Drop Image Upload Box
                Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.blue.shade50,
                  ),
                  child: InkWell(
                    onTap: _isLoading ? null : _handleImageUpload,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 40,
                          color: AppColors.primary,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Drag and drop images here or click to select',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Supported formats: JPG, PNG, GIF',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                              isEditing ? 'Update Product' : 'Create Product',
                              style: TextStyle(color: Colors.white),
                            ),
                    ),
                    SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => context.go('/admin/products'),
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

  void _showAddAttributeDialog() {
    final keyController = TextEditingController();
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Product Attribute'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keyController,
              decoration: InputDecoration(
                labelText: 'Attribute Key (e.g., color)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: valueController,
              decoration: InputDecoration(
                labelText: 'Attribute Value (e.g., red)',
                border: OutlineInputBorder(),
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
              if (keyController.text.isNotEmpty &&
                  valueController.text.isNotEmpty) {
                setState(() {
                  _attributes[keyController.text] = valueController.text;
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddOptionGroupDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Selection Option Group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Option Name (e.g., Color, Size, Length)',
                border: OutlineInputBorder(),
                hintText: 'e.g., Color, Size, Length, Width',
              ),
            ),
            SizedBox(height: 8),
            Text(
              'You can add specific values after creating the group',
              style: TextStyle(fontSize: 12, color: Colors.grey),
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
              if (nameController.text.isNotEmpty) {
                setState(() {
                  _optionGroups.add({
                    'name': nameController.text,
                    'values': <String>[],
                  });
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: Text('Create', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddMediaDialog() {
    final urlController = TextEditingController();
    String selectedType = 'photo';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, dialogSetState) => AlertDialog(
          title: Text('Add Product Media'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: selectedType,
                items: ['photo', 'video'].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  dialogSetState(() => selectedType = value ?? 'photo');
                },
              ),
              SizedBox(height: 12),
              TextField(
                controller: urlController,
                decoration: InputDecoration(
                  labelText: 'Media URL',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (urlController.text.isNotEmpty) {
                  setState(() {
                    _media.add({
                      'type': selectedType,
                      'url': urlController.text,
                      'order': _media.length + 1,
                    });
                  });
                  Navigator.pop(dialogContext);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleImageUpload() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        return; // User cancelled
      }

      final apiService = await ref.read(apiServiceProvider.future);

      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading images...')),
        );
      }

      // Upload images and add to media list
      for (var file in result.files) {
        try {
          String imageUrl;
          final uploadId = widget.productId ?? 'temp-product';
          if (kIsWeb && file.bytes != null) {
            // Web upload using bytes
            imageUrl = await apiService.uploadProductImageWeb(
              uploadId,
              file.name,
              file.bytes!.toList(),
            );
          } else if (file.path != null) {
            // Native upload using file path
            imageUrl = await apiService.uploadProductImage(
              uploadId,
              file.path!,
            );
          } else {
            continue; // Skip if no data available
          }

          if (mounted) {
            setState(() {
              _media.add({
                'type': 'photo',
                'url': imageUrl,
                'order': _media.length + 1,
              });
            });
          }
        } catch (e) {
          print('Error uploading file ${file.name}: $e');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_media.length} image(s) uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading images: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
