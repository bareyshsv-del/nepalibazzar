# Router Integration Guide for Admin System

## GoRouter Configuration (main.dart)

Add these routes to your GoRouter configuration in the admin app's main.dart:

```dart
// In your GoRouter configuration
final adminRouter = GoRouter(
  initialLocation: '/admin/login',
  routes: [
    // Admin Authentication Routes
    GoRoute(
      path: '/admin/setup-super-admin',
      builder: (context, state) => const SetupSuperAdminPage(),
    ),
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginPage(),
    ),
    GoRoute(
      path: '/admin/register',
      builder: (context, state) {
        final code = state.uri.queryParameters['code'];
        if (code == null || code.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text('Invalid invitation code'),
            ),
          );
        }
        return AcceptAdminInvitationPage(invitationCode: code);
      },
    ),
    
    // Admin Dashboard & Management Routes
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboard(),
      redirect: (context, state) {
        // Redirect to login if not authenticated
        final isLoggedIn = _isAdminLoggedIn();
        if (!isLoggedIn) {
          return '/admin/login';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: 'management',
          builder: (context, state) => const AdminManagementPage(),
        ),
        GoRoute(
          path: 'sellers',
          builder: (context, state) => const SellerManagementPage(),
        ),
        GoRoute(
          path: 'orders',
          builder: (context, state) => const OrderManagementPage(),
        ),
        GoRoute(
          path: 'settings',
          builder: (context, state) => const AdminSettingsPage(),
        ),
      ],
    ),
  ],
);

// Helper function to check if admin is logged in
bool _isAdminLoggedIn() {
  // Check SharedPreferences or Riverpod state
  // Return true if valid session token exists
  return false; // Implement actual check
}
```

## Import Statements Required

Add these to your main.dart or create a separate file:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Import new pages
import 'pages/setup_super_admin_page.dart';
import 'pages/admin_login_page.dart';
import 'pages/accept_invitation_page.dart';
import 'pages/admin_management_page.dart';

// Import services
import 'services/admin_auth_service.dart';
import 'services/admin_management_service.dart';
```

## Authentication Guard Middleware

Create a new file: `lib/middleware/admin_auth_guard.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/admin_auth_service.dart';

/// Middleware to check if user is authenticated admin
Future<bool> isAdminAuthenticated(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('admin_session_token');
  
  if (token == null) {
    return false;
  }
  
  // Optional: Validate token is not expired
  // by making a request to verify token endpoint
  
  return true;
}

/// Redirect to login if not authenticated
Future<String?> redirectIfNotAdmin(
  BuildContext context,
  GoRouterState state,
) async {
  final isAuth = await isAdminAuthenticated(context);
  if (!isAuth) {
    return '/admin/login';
  }
  return null;
}

/// Redirect to dashboard if already authenticated
Future<String?> redirectIfAdmin(
  BuildContext context,
  GoRouterState state,
) async {
  final isAuth = await isAdminAuthenticated(context);
  if (isAuth) {
    return '/admin/dashboard';
  }
  return null;
}
```

## Setup Steps

### 1. Update pubspec.yaml

```yaml
dependencies:
  # Already included
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.4.0
  go_router: ^12.0.0
  dio: ^5.3.0
  
  # Might need to add
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1
  shared_preferences: ^2.2.2

dev_dependencies:
  build_runner: ^2.4.6
  freezed: ^2.4.5
  json_serializable: ^6.7.1
```

### 2. Generate Code

After updating pubspec.yaml, run:

```bash
cd frontend/admin_app
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- `admin_model.freezed.dart` (Freezed data classes)
- `admin_model.g.dart` (JSON serialization)

### 3. Create Placeholder Pages

If these pages don't exist yet, create placeholders:

```dart
// lib/pages/admin_dashboard.dart
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin Dashboard')),
      body: Center(child: Text('Dashboard')),
    );
  }
}

// lib/pages/seller_management_page.dart
class SellerManagementPage extends StatelessWidget {
  const SellerManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sellers')),
      body: Center(child: Text('Seller Management')),
    );
  }
}

// lib/pages/order_management_page.dart
class OrderManagementPage extends StatelessWidget {
  const OrderManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Orders')),
      body: Center(child: Text('Order Management')),
    );
  }
}

// lib/pages/admin_settings_page.dart
class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Center(child: Text('Settings')),
    );
  }
}
```

### 4. Update main.dart

Replace your main function with ProviderScope and router:

```dart
void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter(
      initialLocation: '/admin/login',
      routes: [
        // ... routes defined above ...
      ],
    );

    return MaterialApp.router(
      routerConfig: router,
      title: 'Nepali Bazzar Admin',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
    );
  }
}
```

## Environment Configuration

### Create file: `lib/config/api_config.dart`

```dart
class ApiConfig {
  static const String apiBaseUrl = 'http://localhost:8080';
  
  // Use different URLs per environment
  static String getApiBaseUrl() {
    const String env = String.fromEnvironment(
      'ENVIRONMENT',
      defaultValue: 'development',
    );
    
    switch (env) {
      case 'production':
        return 'https://api.nepalibazzar.com';
      case 'staging':
        return 'https://staging-api.nepalibazzar.com';
      case 'development':
      default:
        return 'http://localhost:8080';
    }
  }
}
```

Update DIO configuration in services:

```dart
final dioProvider = Provider((ref) {
  final dio = Dio();
  dio.options.baseURL = ApiConfig.getApiBaseUrl();
  
  // Add interceptors for auth token
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = /* get token from SharedPreferences */;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ),
  );
  
  return dio;
});
```

## Testing the Integration

### Test 1: Super Admin Setup
```bash
# Run the app
flutter run

# Navigate to http://localhost:5000/admin/setup-super-admin
# Fill in form and submit
# Should redirect to /admin/dashboard
```

### Test 2: Admin Login
```bash
# Run the app
flutter run

# Navigate to http://localhost:5000/admin/login
# Enter credentials
# Should redirect to /admin/dashboard
```

### Test 3: Accept Invitation
```bash
# From email, click: https://admin.app/register?code=ABC123...
# Complete registration form
# Should redirect to /admin/dashboard
```

## Common Issues & Solutions

### Issue: Code generation failed
**Solution**: 
```bash
flutter pub run build_runner build --delete-conflicting-outputs
flutter pub run build_runner clean
flutter pub get
flutter pub run build_runner build
```

### Issue: Router not working
**Solution**: Make sure to use `MaterialApp.router()` instead of `MaterialApp()`

### Issue: Session token not persisting
**Solution**: Add to app startup:
```dart
@override
void initState() {
  super.initState();
  _loadSession();
}

Future<void> _loadSession() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('admin_session_token');
  if (token != null) {
    // Token exists, user is logged in
    // Update router state accordingly
  }
}
```

### Issue: Dio requests failing
**Solution**: Check that:
1. Backend is running on configured port
2. CORS is enabled in backend
3. Bearer token is properly formatted in headers
4. API endpoints match exactly

## Next Steps After Integration

1. ✅ Test all authentication flows
2. ✅ Test routing and redirects
3. ✅ Implement backend database repositories
4. ✅ Add password hashing
5. ✅ Add JWT token generation
6. ✅ Add email service integration
7. ✅ Deploy to staging environment
8. ✅ Run comprehensive tests
9. ✅ Deploy to production

## Reference Files

- Main Router Config: Update your `main.dart`
- Auth Guard: Create `lib/middleware/admin_auth_guard.dart`
- API Config: Create `lib/config/api_config.dart`
- New Pages: All in `lib/pages/admin_*.dart`
- Services: All in `lib/services/admin_*.dart`
- Models: All in `lib/models/admin_model.dart`
