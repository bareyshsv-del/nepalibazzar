import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/back_button_header.dart';
import '../services/api_service.dart';

// Providers for vendor and products
final craftsmanProfileProvider =
    FutureProvider.family<Map<String, dynamic>, String>(
        (ref, craftsmanId) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return await apiService.getCraftsman(craftsmanId);
});

final vendorProductsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, vendorId) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  // Fetch all products and filter by vendor
  // TODO: Implement backend filtering by vendorId
  final products = await apiService.getProducts();
  // For now, return empty - backend needs to implement vendor product filtering
  return [];
});

class VendorViewPage extends ConsumerWidget {
  final String vendorId;

  const VendorViewPage({
    Key? key,
    required this.vendorId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final craftsmanAsync = ref.watch(craftsmanProfileProvider(vendorId));
    final productsAsync = ref.watch(vendorProductsProvider(vendorId));

    return craftsmanAsync.when(
      loading: () => AdminScaffold(
        title: 'Vendor Profile',
        currentRoute: '/admin/vendors',
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => AdminScaffold(
        title: 'Vendor Profile',
        currentRoute: '/admin/vendors',
        body: Center(child: Text('Error loading vendor: $err')),
      ),
      data: (craftsman) {
        return AdminScaffold(
          title: 'Vendor Profile',
          currentRoute: '/admin/vendors',
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with back button
                BackButtonHeader(
                  title: craftsman['name'] ?? 'Vendor',
                  showBackButton: true,
                  onBackPressed: () => context.go('/admin/vendors'),
                ),
                SizedBox(height: 24),

                // Vendor Details Card
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name
                        Text(
                          craftsman['name'] ?? 'N/A',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 8),

                        // Status badge
                        Chip(
                          label: Text(craftsman['status'] ?? 'PENDING'),
                          backgroundColor: _getStatusColor(craftsman['status']),
                          labelStyle: TextStyle(color: Colors.white),
                        ),
                        SizedBox(height: 16),

                        // Bio
                        if (craftsman['bio'] != null &&
                            craftsman['bio'].toString().isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bio',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                craftsman['bio'],
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                              SizedBox(height: 16),
                            ],
                          ),

                        // Specializations
                        if (craftsman['specialized_in'] != null &&
                            (craftsman['specialized_in'] as List).isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Specializations',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: (craftsman['specialized_in'] as List)
                                    .map((spec) => Chip(
                                          label: Text(spec.toString()),
                                          backgroundColor: AppColors.primary
                                              .withOpacity(0.1),
                                        ))
                                    .toList(),
                              ),
                              SizedBox(height: 16),
                            ],
                          ),

                        // Experience Years
                        Row(
                          children: [
                            Text(
                              'Experience: ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text('${craftsman['experience_years'] ?? 0} years'),
                          ],
                        ),
                        SizedBox(height: 8),

                        // Certifications
                        if (craftsman['certifications'] != null &&
                            (craftsman['certifications'] as List).isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Certifications',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 8),
                              ...(craftsman['certifications'] as List)
                                  .map((cert) => Text('• ${cert.toString()}'))
                                  .toList(),
                              SizedBox(height: 16),
                            ],
                          ),

                        // Rich Text Biography
                        if (craftsman['vendor_biography'] != null &&
                            craftsman['vendor_biography'] is Map)
                          _buildRichBiography(craftsman['vendor_biography']
                              as Map<String, dynamic>),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24),

                // Products Section
                Text(
                  'Products from this Vendor',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),

                // Products List
                Expanded(
                  child: productsAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (err, stack) => Center(
                      child: Text('Error loading products: $err'),
                    ),
                    data: (products) {
                      if (products.isEmpty) {
                        return Center(
                          child: Text('No products from this vendor yet'),
                        );
                      }

                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return Card(
                            elevation: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product Image
                                Container(
                                  height: 150,
                                  color: Colors.grey[300],
                                  child: Center(
                                    child: Icon(Icons.image, size: 40),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product['name'] ?? 'N/A',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        '\$${product['price'] ?? 0}',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRichBiography(Map<String, dynamic> biography) {
    final intro = biography['intro'] as String?;
    final blocks = biography['biography'] as List?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        if (intro != null && intro.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              intro,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        if (blocks != null && blocks.isNotEmpty)
          ...blocks.map((block) {
            if (block is! Map<String, dynamic>) return SizedBox.shrink();

            final type = block['type'] as String?;
            final content = block['content'] as String?;

            switch (type) {
              case 'heading':
                return Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Text(
                    content ?? '',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              case 'paragraph':
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    content ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                );
              case 'divider':
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                );
              default:
                return SizedBox.shrink();
            }
          }).toList(),
      ],
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'VERIFIED':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'SUSPENDED':
        return Colors.red;
      case 'DEACTIVATED':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}
