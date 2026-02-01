import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../services/admin_auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminScaffold extends ConsumerWidget {
  final String title;
  final Widget body;
  final String currentRoute;

  const AdminScaffold({
    Key? key,
    required this.title,
    required this.body,
    required this.currentRoute,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDashboard = currentRoute == '/admin/dashboard';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: isDashboard
            ? null
            : IconButton(
                icon: Icon(Icons.arrow_back),
                onPressed: () => context.go('/admin/dashboard'),
                tooltip: 'Back to Dashboard',
              ),
        actions: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: PopupMenuButton(
                child: Icon(Icons.person),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    child: Text('Logout'),
                    onTap: () async {
                      final authService =
                          await ref.read(adminAuthServiceProvider.future);
                      await authService.logout();
                      if (context.mounted) {
                        context.go('/admin/login');
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: body,
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.admin_panel_settings, color: Colors.white, size: 40),
                SizedBox(height: 8),
                Text(
                  'Nepali Bazzar Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.dashboard,
            label: 'Dashboard',
            route: '/admin/dashboard',
          ),
          Divider(),
          Text(
            'MANAGEMENT',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.shopping_bag,
            label: 'Products',
            route: '/admin/products',
          ),
          _buildDrawerItem(
            context,
            icon: Icons.category,
            label: 'Categories',
            route: '/admin/categories',
          ),
          _buildDrawerItem(
            context,
            icon: Icons.business,
            label: 'Vendors',
            route: '/admin/vendors',
          ),
          Divider(),
          Text(
            'ADMIN',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.admin_panel_settings,
            label: 'Manage Admins',
            route: '/admin/management',
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String route,
  }) {
    final isActive = currentRoute == route;
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppColors.primary : Colors.grey.shade600,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isActive ? AppColors.primary : Colors.black87,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isActive,
      onTap: () {
        Navigator.pop(context);
        context.go(route);
      },
    );
  }
}
