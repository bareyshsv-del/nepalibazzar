import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

/// A reusable header widget with a back button
/// Can be used at the top of page content to provide an explicit back button
class BackButtonHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBackPressed;
  final bool showBackButton;

  const BackButtonHeader({
    Key? key,
    required this.title,
    this.onBackPressed,
    this.showBackButton = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!showBackButton) {
      return Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: onBackPressed ?? () => context.go('/admin/dashboard'),
            tooltip: 'Back to Dashboard',
            color: AppColors.primary,
          ),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

/// A simple back button for inline use
class AdminBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final bool isSecondary;

  const AdminBackButton({
    Key? key,
    this.onPressed,
    this.label = 'Back',
    this.isSecondary = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: Icon(Icons.arrow_back),
      label: Text(label),
      onPressed: onPressed ?? () => context.go('/admin/dashboard'),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSecondary ? Colors.grey.shade300 : AppColors.primary,
        foregroundColor: isSecondary ? Colors.black87 : Colors.white,
      ),
    );
  }
}
