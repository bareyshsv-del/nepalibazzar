import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_scaffold.dart';
import '../services/api_service.dart';

// Providers for dashboard stats
final productsCountProvider = FutureProvider<int>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return apiService.getProductsCount();
});

final vendorsCountProvider = FutureProvider<int>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return apiService.getVendorsCount();
});

final categoriesCountProvider = FutureProvider<int>((ref) async {
  final apiService = await ref.watch(apiServiceProvider.future);
  return apiService.getCategoriesCount();
});

class DashboardPage extends ConsumerWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdminScaffold(
      title: 'Admin Dashboard',
      currentRoute: '/admin/dashboard',
      body: Padding(
        padding: EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              _buildWelcomeSection(),
              SizedBox(height: 32),

              // Main Menu Grid
              _buildMenuGrid(context),
              SizedBox(height: 32),

              // Quick Stats Section
              _buildQuickStats(ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome to Nepali Bazzar Admin',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Manage your marketplace, products, vendors, and categories',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Management',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _buildMenuCard(
              context,
              icon: Icons.shopping_bag,
              title: 'Products',
              subtitle: 'Manage all products',
              color: Colors.blue,
              onTap: () => context.go('/admin/products'),
            ),
            _buildMenuCard(
              context,
              icon: Icons.category,
              title: 'Categories',
              subtitle: 'Manage categories',
              color: Colors.purple,
              onTap: () => context.go('/admin/categories'),
            ),
            _buildMenuCard(
              context,
              icon: Icons.business,
              title: 'Vendors',
              subtitle: 'Manage vendors',
              color: Colors.orange,
              onTap: () => context.go('/admin/vendors'),
            ),
            _buildMenuCard(
              context,
              icon: Icons.admin_panel_settings,
              title: 'Admin Management',
              subtitle: 'Manage admins',
              color: Colors.green,
              onTap: () => context.go('/admin/management'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),
              SizedBox(height: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _buildStatCardWithData(
              ref,
              label: 'Total Products',
              provider: productsCountProvider,
              icon: Icons.shopping_bag,
              color: Colors.blue,
            ),
            _buildStatCardWithData(
              ref,
              label: 'Total Vendors',
              provider: vendorsCountProvider,
              icon: Icons.business,
              color: Colors.orange,
            ),
            _buildStatCardWithData(
              ref,
              label: 'Total Categories',
              provider: categoriesCountProvider,
              icon: Icons.category,
              color: Colors.purple,
            ),
            _buildStatCard(
              label: 'Active Admins',
              value: '5',
              icon: Icons.admin_panel_settings,
              color: Colors.green,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildStatCardWithData(
  WidgetRef ref, {
  required String label,
  required FutureProvider<int> provider,
  required IconData icon,
  required Color color,
}) {
  final countAsync = ref.watch(provider);

  return Card(
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: color),
          SizedBox(height: 12),
          countAsync.when(
            loading: () => SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            error: (err, stack) => Text(
              '—',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            data: (count) => Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
