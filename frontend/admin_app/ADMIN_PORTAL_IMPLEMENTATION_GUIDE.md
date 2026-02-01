# Admin Portal - Multi-Vendor Implementation Guide

## Overview
This guide provides step-by-step implementation details for the admin portal screens that support the multi-vendor marketplace.

---

## 1. Product Management Screens

### 1.1 Create NB Product Screen
**File**: `lib/screens/admin/products/create_product_screen.dart`

```dart
class CreateProductScreen extends ConsumerStatefulWidget {
  const CreateProductScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CreateProductScreen> createState() =>
      _CreateProductScreenState();
}

class _CreateProductScreenState extends ConsumerState<CreateProductScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _skuController;
  late TextEditingController _quantityController;

  String? _selectedCategoryId;
  bool _isLimitedEdition = false;
  List<String> _tags = [];
  List<ProductMedia> _mediaItems = [];
  ProductStatus _status = ProductStatus.draft;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _priceController = TextEditingController();
    _skuController = TextEditingController();
    _quantityController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _skuController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _createProduct() async {
    // Validate form
    if (_titleController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _selectedCategoryId == null ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    final productService = ref.read(adminProductServiceProvider);
    
    final product = ProductRequest(
      title: _titleController.text,
      description: _descriptionController.text,
      sku: _skuController.text.isNotEmpty ? _skuController.text : null,
      basePriceNpl: double.parse(_priceController.text),
      primaryCategoryId: _selectedCategoryId!,
      quantityAvailable: int.parse(_quantityController.text),
      isLimitedEdition: _isLimitedEdition,
      tags: _tags,
      status: _status.name,
    );

    try {
      final result = await productService.createNBProduct(product);
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product created successfully')),
        );
        context.go('/admin/products');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create NB Product'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Title
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Product Title *',
                  hintText: 'e.g., Handwoven Pashmina Shawl',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLength: 500,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Detailed product description...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 5,
                maxLength: 2000,
              ),
              const SizedBox(height: 16),

              // Category Selection
              DropdownButtonFormField<String>(
                value: _selectedCategoryId,
                decoration: InputDecoration(
                  labelText: 'Category *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'cat-1',
                    child: Text('Textiles'),
                  ),
                  DropdownMenuItem(
                    value: 'cat-2',
                    child: Text('Crafts'),
                  ),
                  DropdownMenuItem(
                    value: 'cat-3',
                    child: Text('Art'),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedCategoryId = value);
                },
              ),
              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'Price (NPL) *',
                  prefixText: 'Rs. ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              // SKU
              TextFormField(
                controller: _skuController,
                decoration: InputDecoration(
                  labelText: 'SKU (Optional)',
                  hintText: 'NB-PASH-001',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quantity
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: 'Quantity Available *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // Limited Edition Switch
              SwitchListTile(
                title: const Text('Limited Edition'),
                value: _isLimitedEdition,
                onChanged: (value) {
                  setState(() => _isLimitedEdition = value);
                },
              ),
              const SizedBox(height: 16),

              // Tags Input
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tags',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._tags.map((tag) => Chip(
                      label: Text(tag),
                      onDeleted: () {
                        setState(() => _tags.remove(tag));
                      },
                    )),
                    ActionChip(
                      label: const Text('+ Add Tag'),
                      onPressed: () {
                        // Show dialog to add tag
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Status Selection
              DropdownButtonFormField<ProductStatus>(
                value: _status,
                decoration: InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: ProductStatus.values
                    .map((status) => DropdownMenuItem(
                      value: status,
                      child: Text(status.name.toUpperCase()),
                    ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createProduct,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Create Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 1.2 Products List Screen with Filters
**File**: `lib/screens/admin/products/products_list_screen.dart`

```dart
class ProductsListScreen extends ConsumerStatefulWidget {
  const ProductsListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProductsListScreen> createState() =>
      _ProductsListScreenState();
}

class _ProductsListScreenState extends ConsumerState<ProductsListScreen> {
  int _currentPage = 1;
  ProductOwnershipType? _selectedOwnershipFilter;
  String? _selectedStatusFilter;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(
      adminProductsProvider(
        page: _currentPage,
        ownershipType: _selectedOwnershipFilter?.name,
        status: _selectedStatusFilter,
        search: _searchQuery,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/products/create'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Search and Filters
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
                const SizedBox(height: 12),

                // Filter Chips
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('All Products'),
                      selected: _selectedOwnershipFilter == null,
                      onSelected: (selected) {
                        setState(() {
                          _selectedOwnershipFilter = null;
                          _currentPage = 1;
                        });
                      },
                    ),
                    FilterChip(
                      label: const Text('NB-Owned'),
                      selected: _selectedOwnershipFilter == ProductOwnershipType.nbOwned,
                      onSelected: (selected) {
                        setState(() {
                          _selectedOwnershipFilter = ProductOwnershipType.nbOwned;
                          _currentPage = 1;
                        });
                      },
                    ),
                    FilterChip(
                      label: const Text('NB-Represented'),
                      selected: _selectedOwnershipFilter == ProductOwnershipType.nbRepresented,
                      onSelected: (selected) {
                        setState(() {
                          _selectedOwnershipFilter = ProductOwnershipType.nbRepresented;
                          _currentPage = 1;
                        });
                      },
                    ),
                    FilterChip(
                      label: const Text('Seller-Owned'),
                      selected: _selectedOwnershipFilter == ProductOwnershipType.sellerOwned,
                      onSelected: (selected) {
                        setState(() {
                          _selectedOwnershipFilter = ProductOwnershipType.sellerOwned;
                          _currentPage = 1;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Products List
          Expanded(
            child: productsAsync.when(
              data: (productsPaginatedData) {
                return ListView.builder(
                  itemCount: productsPaginatedData.products.length,
                  itemBuilder: (context, index) {
                    final product = productsPaginatedData.products[index];
                    return ProductListTile(
                      product: product,
                      onEdit: () {
                        context.push('/admin/products/${product.id}/edit');
                      },
                      onDelete: () {
                        // Show delete dialog
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => Center(child: Text('Error: $err')),
            ),
          ),

          // Pagination
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _currentPage > 1
                      ? () {
                          setState(() => _currentPage--);
                        }
                      : null,
                  child: const Text('Previous'),
                ),
                const SizedBox(width: 16),
                Text('Page $_currentPage'),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _currentPage++);
                  },
                  child: const Text('Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 2. Vendor Management Screens

### 2.1 Vendors List Screen
**File**: `lib/screens/admin/vendors/vendors_list_screen.dart`

```dart
class VendorsListScreen extends ConsumerStatefulWidget {
  const VendorsListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<VendorsListScreen> createState() =>
      _VendorsListScreenState();
}

class _VendorsListScreenState extends ConsumerState<VendorsListScreen> {
  int _currentPage = 1;
  String? _statusFilter;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final vendorsAsync = ref.watch(
      adminVendorsProvider(
        page: _currentPage,
        status: _statusFilter,
        search: _searchQuery,
      ),
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Partner Vendors'),
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All Vendors'),
              Tab(text: 'Active'),
              Tab(text: 'Paused'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/admin/vendors/add'),
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            // Search
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search vendors by name or email...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),

            // Vendors List
            Expanded(
              child: vendorsAsync.when(
                data: (vendorsPaginatedData) {
                  return ListView.builder(
                    itemCount: vendorsPaginatedData.vendors.length,
                    itemBuilder: (context, index) {
                      final vendor = vendorsPaginatedData.vendors[index];
                      return VendorListTile(
                        vendor: vendor,
                        onTap: () {
                          context.push('/admin/vendors/${vendor.sellerId}');
                        },
                      );
                    },
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (err, st) => Center(child: Text('Error: $err')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VendorListTile extends StatelessWidget {
  final VendorPartnershipDto vendor;
  final VoidCallback onTap;

  const VendorListTile({
    Key? key,
    required this.vendor,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        onTap: onTap,
        title: Text(vendor.sellerName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(vendor.sellerEmail),
            const SizedBox(height: 4),
            Text(
              'Products: ${vendor.totalProducts} | Commission: ${vendor.commissionPercentage}%',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: vendor.partnershipStatus == 'ACTIVE'
                    ? Colors.green
                    : Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                vendor.partnershipStatus,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Rs. ${vendor.ytdSalesNpl.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 2.2 Add Vendor Screen
**File**: `lib/screens/admin/vendors/add_vendor_screen.dart`

```dart
class AddVendorScreen extends ConsumerStatefulWidget {
  const AddVendorScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddVendorScreen> createState() => _AddVendorScreenState();
}

class _AddVendorScreenState extends ConsumerState<AddVendorScreen> {
  String? _selectedSellerId;
  double _commissionPercentage = 15.0;
  String _paymentFrequency = 'MONTHLY';
  bool _adminCanCreateProducts = false;
  bool _adminCanEditProducts = true;
  bool _adminCanDeleteProducts = false;
  bool _adminCanManagePrices = false;

  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _createPartnership() async {
    if (_selectedSellerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a seller')),
      );
      return;
    }

    final vendorService = ref.read(adminVendorServiceProvider);
    
    final partnership = CreateVendorPartnershipRequest(
      sellerId: _selectedSellerId!,
      commissionPercentage: _commissionPercentage,
      paymentFrequency: _paymentFrequency,
      adminCanCreateProducts: _adminCanCreateProducts,
      adminCanEditProducts: _adminCanEditProducts,
      adminCanDeleteProducts: _adminCanDeleteProducts,
      adminCanManagePrices: _adminCanManagePrices,
      partnershipNotes: _notesController.text.isNotEmpty
          ? _notesController.text
          : null,
    );

    try {
      await vendorService.createPartnership(partnership);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Partnership created successfully')),
      );
      context.go('/admin/vendors');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sellersAsync = ref.watch(
      availableSellersForPartnershipProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Vendor Partnership'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Seller Selection
            const Text(
              'Select Seller',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            sellersAsync.when(
              data: (sellers) => DropdownButtonFormField<String>(
                value: _selectedSellerId,
                decoration: InputDecoration(
                  hintText: 'Select a seller',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: sellers
                    .map((seller) => DropdownMenuItem(
                      value: seller.id,
                      child: Text(seller.businessName ?? seller.userEmail),
                    ))
                    .toList(),
                onChanged: (value) {
                  setState(() => _selectedSellerId = value);
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => Text('Error: $err'),
            ),
            const SizedBox(height: 24),

            // Commission Configuration
            const Text(
              'Commission Structure',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            
            Slider(
              value: _commissionPercentage,
              min: 5,
              max: 50,
              divisions: 45,
              label: '${_commissionPercentage.toStringAsFixed(1)}%',
              onChanged: (value) {
                setState(() => _commissionPercentage = value);
              },
            ),
            Text(
              'Commission Rate: ${_commissionPercentage.toStringAsFixed(1)}%',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _paymentFrequency,
              decoration: InputDecoration(
                labelText: 'Payment Frequency',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'WEEKLY', child: Text('Weekly')),
                DropdownMenuItem(value: 'BIWEEKLY', child: Text('Biweekly')),
                DropdownMenuItem(value: 'MONTHLY', child: Text('Monthly')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _paymentFrequency = value);
                }
              },
            ),
            const SizedBox(height: 24),

            // Admin Permissions
            const Text(
              'Admin Permissions',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),

            Card(
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('Can create products'),
                    value: _adminCanCreateProducts,
                    onChanged: (value) {
                      setState(() => _adminCanCreateProducts = value ?? false);
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Can edit products'),
                    value: _adminCanEditProducts,
                    onChanged: (value) {
                      setState(() => _adminCanEditProducts = value ?? false);
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Can delete products'),
                    value: _adminCanDeleteProducts,
                    onChanged: (value) {
                      setState(() => _adminCanDeleteProducts = value ?? false);
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Can manage prices'),
                    value: _adminCanManagePrices,
                    onChanged: (value) {
                      setState(() => _adminCanManagePrices = value ?? false);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Partnership Notes (Optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _createPartnership,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Create Partnership'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 2.3 Vendor Details Screen
**File**: `lib/screens/admin/vendors/vendor_details_screen.dart`

```dart
class VendorDetailsScreen extends ConsumerWidget {
  final String sellerId;

  const VendorDetailsScreen({
    Key? key,
    required this.sellerId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorAsync = ref.watch(
      adminVendorDetailsProvider(sellerId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor Details'),
        elevation: 0,
      ),
      body: vendorAsync.when(
        data: (vendor) => DefaultTabController(
          length: 3,
          child: Column(
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.sellerProfile.businessName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(vendor.sellerProfile.userEmail),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Status',
                                  style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: vendor.partnership.partnershipStatus ==
                                          'ACTIVE'
                                      ? Colors.green
                                      : Colors.orange,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  vendor.partnership.partnershipStatus,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Commission',
                                  style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                '${vendor.partnership.commissionPercentage}%',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('YTD Sales',
                                  style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                'Rs. ${vendor.metrics.ytdSalesNpl.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Tabs
              TabBar(
                tabs: const [
                  Tab(text: 'Products'),
                  Tab(text: 'Sales'),
                  Tab(text: 'Settings'),
                ],
              ),

              // TabBarView
              Expanded(
                child: TabBarView(
                  children: [
                    // Products Tab
                    VendorProductsTab(sellerId: sellerId),

                    // Sales Tab
                    VendorSalesTab(sellerId: sellerId),

                    // Settings Tab
                    VendorSettingsTab(
                      sellerId: sellerId,
                      partnership: vendor.partnership,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
```

---

## 3. Riverpod Providers

### 3.1 Product Providers
**File**: `lib/providers/admin/admin_products_provider.dart`

```dart
// Product service provider
final adminProductServiceProvider = Provider((ref) {
  return AdminProductService(ref.watch(httpClientProvider));
});

// Create products provider
final adminProductsProvider = FutureProvider.family<
    ProductsPaginatedResponse,
    ({int page, String? ownershipType, String? status, String? search})>((ref, params) async {
  final service = ref.watch(adminProductServiceProvider);
  return service.getProducts(
    page: params.page,
    ownershipType: params.ownershipType,
    status: params.status,
    search: params.search,
  );
});

// Get single product provider
final adminProductDetailsProvider =
    FutureProvider.family<ProductDetailsDto, String>((ref, productId) async {
  final service = ref.watch(adminProductServiceProvider);
  return service.getProductDetails(productId);
});
```

### 3.2 Vendor Providers
**File**: `lib/providers/admin/admin_vendors_provider.dart`

```dart
// Vendor service provider
final adminVendorServiceProvider = Provider((ref) {
  return AdminVendorService(ref.watch(httpClientProvider));
});

// Get vendors provider
final adminVendorsProvider = FutureProvider.family<
    VendorsPaginatedResponse,
    ({int page, String? status, String? search})>((ref, params) async {
  final service = ref.watch(adminVendorServiceProvider);
  return service.getVendors(
    page: params.page,
    status: params.status,
    search: params.search,
  );
});

// Get vendor details provider
final adminVendorDetailsProvider =
    FutureProvider.family<VendorDetailsDto, String>((ref, sellerId) async {
  final service = ref.watch(adminVendorServiceProvider);
  return service.getVendorDetails(sellerId);
});

// Available sellers for partnership (non-partnered sellers)
final availableSellersForPartnershipProvider =
    FutureProvider<List<SellerDto>>((ref) async {
  final service = ref.watch(adminVendorServiceProvider);
  return service.getAvailableSellersForPartnership();
});
```

---

## 4. Navigation Routes

### 4.1 GoRouter Configuration
**File**: `lib/config/router/admin_router.dart`

```dart
final adminRoutes = [
  // Dashboard
  GoRoute(
    path: '/admin',
    name: 'admin_dashboard',
    builder: (context, state) => const AdminDashboardScreen(),
  ),

  // Products
  GoRoute(
    path: '/admin/products',
    name: 'admin_products',
    builder: (context, state) => const ProductsListScreen(),
  ),
  GoRoute(
    path: '/admin/products/create',
    name: 'create_product',
    builder: (context, state) => const CreateProductScreen(),
  ),
  GoRoute(
    path: '/admin/products/:id/edit',
    name: 'edit_product',
    builder: (context, state) {
      final productId = state.pathParameters['id']!;
      return EditProductScreen(productId: productId);
    },
  ),

  // Vendors
  GoRoute(
    path: '/admin/vendors',
    name: 'admin_vendors',
    builder: (context, state) => const VendorsListScreen(),
  ),
  GoRoute(
    path: '/admin/vendors/add',
    name: 'add_vendor',
    builder: (context, state) => const AddVendorScreen(),
  ),
  GoRoute(
    path: '/admin/vendors/:seller_id',
    name: 'vendor_details',
    builder: (context, state) {
      final sellerId = state.pathParameters['seller_id']!;
      return VendorDetailsScreen(sellerId: sellerId);
    },
  ),

  // Commissions
  GoRoute(
    path: '/admin/commissions',
    name: 'admin_commissions',
    builder: (context, state) => const CommissionsListScreen(),
  ),
];
```

---

## 5. Data Transfer Objects (DTOs)

### 5.1 Product DTOs
**File**: `lib/models/admin/product_dto.dart`

```dart
class ProductsPaginatedResponse {
  final int total;
  final int page;
  final int limit;
  final List<ProductListItemDto> products;

  ProductsPaginatedResponse({
    required this.total,
    required this.page,
    required this.limit,
    required this.products,
  });

  factory ProductsPaginatedResponse.fromJson(Map<String, dynamic> json) {
    return ProductsPaginatedResponse(
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      products: (json['products'] as List)
          .map((e) => ProductListItemDto.fromJson(e))
          .toList(),
    );
  }
}

class ProductListItemDto {
  final String id;
  final String title;
  final String sellerId;
  final String sellerName;
  final String ownershipType;
  final String? adminCreatedBy;
  final double basePriceNpl;
  final String status;
  final int quantityAvailable;
  final int viewCount;
  final int orderCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductListItemDto({
    required this.id,
    required this.title,
    required this.sellerId,
    required this.sellerName,
    required this.ownershipType,
    this.adminCreatedBy,
    required this.basePriceNpl,
    required this.status,
    required this.quantityAvailable,
    required this.viewCount,
    required this.orderCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductListItemDto.fromJson(Map<String, dynamic> json) {
    return ProductListItemDto(
      id: json['id'],
      title: json['title'],
      sellerId: json['seller_id'],
      sellerName: json['seller_name'],
      ownershipType: json['ownership_type'],
      adminCreatedBy: json['admin_created_by'],
      basePriceNpl: (json['base_price_npl'] as num).toDouble(),
      status: json['status'],
      quantityAvailable: json['quantity_available'],
      viewCount: json['view_count'] ?? 0,
      orderCount: json['order_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
```

---

## Implementation Checklist

- [ ] Create product management screens
- [ ] Create vendor management screens
- [ ] Implement product API service
- [ ] Implement vendor API service
- [ ] Create Riverpod providers
- [ ] Set up GoRouter routes
- [ ] Add admin navigation menu
- [ ] Implement permission checks
- [ ] Add form validation
- [ ] Add error handling
- [ ] Style UI components
- [ ] Test all screens
- [ ] Add loading states
- [ ] Add empty states
- [ ] Create responsive layouts
