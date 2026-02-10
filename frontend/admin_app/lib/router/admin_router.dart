import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/vendor_model.dart';
import '../pages/admin_login_page.dart';
import '../pages/setup_super_admin_page.dart';
import '../pages/accept_invitation_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/admin_management_page.dart';
import '../pages/products_list_page.dart';
import '../pages/product_create_edit_page.dart';
import '../pages/categories_page.dart';
import '../pages/category_create_edit_page.dart';
import '../pages/vendor_management_page.dart';
import '../pages/vendor_create_edit_page.dart';
import '../pages/vendor_view_page.dart';
import '../services/admin_auth_service.dart';

// ============================================================================
// ADMIN APP ROUTER WITH LOGIN PROTECTION
// ============================================================================

// Routes that don't require authentication
const _publicAdminRoutes = [
  '/admin/login',
  '/admin/setup-super-admin',
  '/admin/register',
];

/// AdminAuthGuard checks if user is logged in
/// Redirects to login if not authenticated
class AdminAuthGuard extends GoRouteData {
  const AdminAuthGuard();

  @override
  Future<String?> redirect(BuildContext context, GoRouterState state) async {
    final container = ProviderContainer();

    try {
      final authService = await container.read(adminAuthServiceProvider.future);
      final isLoggedIn = authService.isLoggedIn();

      // If trying to access protected route and not logged in, redirect to login
      if (!isLoggedIn && !_publicAdminRoutes.contains(state.uri.path)) {
        return '/admin/login';
      }

      // If logged in and trying to access login/setup, redirect to dashboard
      if (isLoggedIn &&
          (state.uri.path == '/admin/login' ||
              state.uri.path == '/admin/setup-super-admin')) {
        return '/admin/dashboard';
      }
    } catch (e) {
      print('Auth check error: $e');
      // On error, allow access to public routes
      if (!_publicAdminRoutes.contains(state.uri.path)) {
        return '/admin/login';
      }
    }

    return null;
  }
}

/// Creates the admin app router with authentication
GoRouter createAdminRouter() {
  return GoRouter(
    initialLocation: '/admin/login',
    debugLogDiagnostics: true,
    routes: [
      // ========================================================================
      // PUBLIC ROUTES (No login required)
      // ========================================================================

      GoRoute(
        path: '/admin/login',
        name: 'admin-login',
        builder: (context, state) => const AdminLoginPage(),
        redirect: (context, state) async {
          final container = ProviderContainer();
          try {
            final authService =
                await container.read(adminAuthServiceProvider.future);
            // Redirect to dashboard if already logged in
            if (authService.isLoggedIn()) {
              return '/admin/dashboard';
            }
          } catch (e) {
            // Ignore errors and allow access
          }
          return null;
        },
      ),

      GoRoute(
        path: '/admin/setup-super-admin',
        name: 'setup-super-admin',
        builder: (context, state) => const SetupSuperAdminPage(),
        redirect: (context, state) async {
          final container = ProviderContainer();
          try {
            final authService =
                await container.read(adminAuthServiceProvider.future);
            // Redirect to dashboard if already logged in
            if (authService.isLoggedIn()) {
              return '/admin/dashboard';
            }
          } catch (e) {
            // Ignore errors and allow access
          }
          return null;
        },
      ),

      GoRoute(
        path: '/admin/register',
        name: 'accept-invitation',
        builder: (context, state) {
          final code = state.uri.queryParameters['code'];
          return AcceptAdminInvitationPage(invitationCode: code ?? '');
        },
        redirect: (context, state) async {
          final container = ProviderContainer();
          try {
            final authService =
                await container.read(adminAuthServiceProvider.future);
            // Redirect to dashboard if already logged in
            if (authService.isLoggedIn()) {
              return '/admin/dashboard';
            }
          } catch (e) {
            // Ignore errors and allow access
          }
          return null;
        },
      ),

      // ========================================================================
      // PROTECTED ROUTES (Login required)
      // ========================================================================

      GoRoute(
        path: '/admin/dashboard',
        name: 'admin-dashboard',
        builder: (context, state) => const DashboardPage(),
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      GoRoute(
        path: '/admin/management',
        name: 'admin-management',
        builder: (context, state) => const AdminManagementPage(),
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      // Product Management Routes
      GoRoute(
        path: '/admin/products',
        name: 'products-list',
        builder: (context, state) => const ProductsListPage(),
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      GoRoute(
        path: '/admin/products/create',
        name: 'product-create',
        builder: (context, state) => const ProductCreateEditPage(),
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      GoRoute(
        path: '/admin/products/:id/edit',
        name: 'product-edit',
        builder: (context, state) {
          final productId = state.pathParameters['id'];
          return ProductCreateEditPage(productId: productId);
        },
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      // Category Management Routes
      GoRoute(
        path: '/admin/categories',
        name: 'categories',
        builder: (context, state) => const CategoriesPage(),
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      GoRoute(
        path: '/admin/categories/new',
        name: 'category-create',
        builder: (context, state) => const CategoryCreateEditPage(),
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      GoRoute(
        path: '/admin/categories/:id/edit',
        name: 'category-edit',
        builder: (context, state) {
          final categoryId = state.pathParameters['id'];
          return CategoryCreateEditPage(categoryId: categoryId);
        },
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      GoRoute(
        path: '/admin/categories/:id',
        name: 'category-edit-direct',
        builder: (context, state) {
          final categoryId = state.pathParameters['id'];
          return CategoryCreateEditPage(categoryId: categoryId);
        },
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),
      // Vendor Management Routes
      GoRoute(
        path: '/admin/vendors',
        name: 'vendors',
        builder: (context, state) => const VendorManagementPage(),
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),
      GoRoute(
        path: '/admin/vendors/create',
        name: 'vendor-create',
        builder: (context, state) {
          final vendorType = state.uri.queryParameters['type'];
          return VendorCreateEditPage(
            vendorType: vendorType == 'company'
                ? VendorType.company
                : VendorType.craftsman,
          );
        },
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),
      GoRoute(
        path: '/admin/vendors/view/:id',
        name: 'vendor-view',
        builder: (context, state) {
          final vendorId = state.pathParameters['id'];
          return VendorViewPage(vendorId: vendorId ?? '');
        },
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),
      GoRoute(
        path: '/admin/vendors/:id',
        name: 'vendor-edit',
        builder: (context, state) {
          final vendorId = state.pathParameters['id'];
          final vendorType = state.uri.queryParameters['type'];
          return VendorCreateEditPage(
            vendorId: vendorId,
            vendorType: vendorType == 'company'
                ? VendorType.company
                : VendorType.craftsman,
          );
        },
        redirect: (context, state) async {
          return await _checkAdminAuth(state, context);
        },
      ),

      // Catch-all route for 404
      GoRoute(
        path: '/admin',
        builder: (context, state) {
          return const AdminLoginPage();
        },
      ),
    ],

    // Global error handling
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Page not found: ${state.uri}'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/admin/login'),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    ),

    // Handle routes that require authentication
    redirect: (context, state) async {
      final isPublicRoute = _publicAdminRoutes.contains(state.uri.path);

      // Skip redirect for public routes
      if (isPublicRoute) {
        return null;
      }

      // Check authentication for protected routes
      try {
        final container = ProviderContainer();
        final authService =
            await container.read(adminAuthServiceProvider.future);

        if (!authService.isLoggedIn()) {
          // Store the location they were trying to access for post-login redirect
          return '/admin/login?redirect=${Uri.encodeComponent(state.uri.toString())}';
        }
      } catch (e) {
        print('Auth redirect error: $e');
        return '/admin/login';
      }

      return null;
    },
  );
}

/// Helper function to check admin authentication
Future<String?> _checkAdminAuth(
    GoRouterState state, BuildContext context) async {
  try {
    final container = ProviderContainer();
    final authService = await container.read(adminAuthServiceProvider.future);

    if (!authService.isLoggedIn()) {
      // Redirect to login, preserving the original route
      return '/admin/login?redirect=${Uri.encodeComponent(state.uri.toString())}';
    }
  } catch (e) {
    print('Auth check error: $e');
    return '/admin/login';
  }

  return null;
}

// ============================================================================
// ROUTER PROVIDER
// ============================================================================

final adminRouterProvider = Provider<GoRouter>((ref) {
  return createAdminRouter();
});
