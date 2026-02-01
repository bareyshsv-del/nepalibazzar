import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/admin_router.dart';
import 'theme/app_theme.dart';

/// Admin App with Authentication and Protected Routes
void main() {
  runApp(const ProviderScope(child: AdminAuthApp()));
}

class AdminAuthApp extends ConsumerWidget {
  const AdminAuthApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get the admin router with authentication protection
    final router = ref.watch(adminRouterProvider);

    return MaterialApp.router(
      title: 'Nepali Bazzar Admin',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
