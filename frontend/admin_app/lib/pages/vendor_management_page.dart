import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/back_button_header.dart';
import '../services/api_service.dart';

// Provider to fetch craftsmen
final craftsmenProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final apiService = await ref.watch(apiServiceProvider.future);
    return await apiService.listCraftsmen();
  } catch (e) {
    print('Error fetching craftsmen: $e');
    return [];
  }
});

class VendorManagementPage extends ConsumerStatefulWidget {
  const VendorManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<VendorManagementPage> createState() =>
      _VendorManagementPageState();
}

class _VendorManagementPageState extends ConsumerState<VendorManagementPage> {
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

  void _showAddVendorDialog() {
    // Default to Individual Craftsman
    context.go('/admin/vendors/create?type=craftsman');
  }

  void _handleDeactivateVendor(String vendorId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Deactivate Vendor'),
        content: Text('Are you sure you want to deactivate this vendor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Call vendor service to deactivate
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Vendor deactivated successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: Text(
              'Deactivate',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Vendor Management',
      currentRoute: '/admin/vendors',
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with back button
            BackButtonHeader(
              title: 'Vendor Management',
              showBackButton: true,
              onBackPressed: () => context.go('/admin/vendors'),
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
                      hintText: 'Search vendors...',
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
                  onPressed: _showAddVendorDialog,
                  icon: Icon(Icons.add),
                  label: Text('Add Vendor'),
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

            // Vendors List
            Expanded(
              child: ref.watch(craftsmenProvider).when(
                    loading: () => Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, stack) => Center(
                      child: Text('Error loading vendors: $error'),
                    ),
                    data: (craftsmen) {
                      if (craftsmen.isEmpty) {
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.business,
                                  size: 48,
                                  color: Colors.grey.shade300,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No vendors found',
                                  style: AppTypography.bodyMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Click "Add Vendor" to onboard your first vendor',
                                  style: AppTypography.bodySmall?.copyWith(
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: Table(
                            border: TableBorder(
                              horizontalInside:
                                  BorderSide(color: Colors.grey.shade200),
                            ),
                            columnWidths: {
                              0: FlexColumnWidth(1.5),
                              1: FlexColumnWidth(2),
                              2: FlexColumnWidth(1.5),
                              3: FlexColumnWidth(1),
                              4: FlexColumnWidth(1),
                            },
                            children: [
                              // Header row
                              TableRow(
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                ),
                                children: [
                                  _buildHeaderCell('Name'),
                                  _buildHeaderCell('Bio'),
                                  _buildHeaderCell('Specializations'),
                                  _buildHeaderCell('Status'),
                                  _buildHeaderCell('Actions'),
                                ],
                              ),
                              // Data rows
                              ...craftsmen.map((craftsman) {
                                return TableRow(
                                  children: [
                                    _buildDataCell(craftsman['name'] ?? 'N/A'),
                                    _buildDataCell(craftsman['bio'] ?? ''),
                                    _buildDataCell(
                                      (craftsman['specialized_in'] as List?)
                                              ?.join(', ') ??
                                          '',
                                    ),
                                    _buildDataCell(
                                        craftsman['status'] ?? 'PENDING'),
                                    Padding(
                                      padding: EdgeInsets.all(12),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.visibility),
                                            color: AppColors.primary,
                                            tooltip: 'View',
                                            onPressed: () {
                                              context.go(
                                                '/admin/vendors/view/${craftsman['id']}',
                                              );
                                            },
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.edit),
                                            color: AppColors.primary,
                                            tooltip: 'Edit',
                                            onPressed: () {
                                              context.go(
                                                '/admin/vendors/${craftsman['id']}?type=craftsman',
                                              );
                                            },
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.delete),
                                            color: Colors.red,
                                            tooltip: 'Delete',
                                            onPressed: () =>
                                                _handleDeactivateVendor(
                                                    craftsman['id']),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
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
