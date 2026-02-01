import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_model.dart';
import '../services/admin_management_service.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/back_button_header.dart';

class AdminManagementPage extends ConsumerStatefulWidget {
  const AdminManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminManagementPage> createState() =>
      _AdminManagementPageState();
}

class _AdminManagementPageState extends ConsumerState<AdminManagementPage> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Admin Management',
      currentRoute: '/admin/management',
      body: _buildTabContent(),
    );
  }

  Widget _buildTabContent() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Header with back button
          BackButtonHeader(
            title: 'Admin Management',
            showBackButton: true,
          ),
          SizedBox(height: 16),
          // Tab buttons
          Row(
            children: [
              _buildTabButton('Admins', 0),
              SizedBox(width: 8),
              _buildTabButton('Invite Admin', 1),
              SizedBox(width: 8),
              _buildTabButton('Roles', 2),
            ],
          ),
          SizedBox(height: 20),
          // Tab content
          Expanded(
            child: IndexedStack(
              index: _selectedTabIndex,
              children: [
                _buildAdminsList(),
                _buildInviteAdminForm(),
                _buildAdminRolesList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = _selectedTabIndex == index;
    return ElevatedButton(
      onPressed: () => setState(() => _selectedTabIndex = index),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? AppColors.primary : Colors.grey.shade200,
        foregroundColor: isSelected ? Colors.white : Colors.black,
      ),
      child: Text(label),
    );
  }

  Widget _buildAdminsList() {
    final adminsAsync = ref.watch(adminUsersProvider);

    return adminsAsync.when(
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 48),
            SizedBox(height: 16),
            Text('Error loading admins: $error'),
          ],
        ),
      ),
      data: (admins) {
        if (admins.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people, color: Colors.grey, size: 48),
                SizedBox(height: 16),
                Text('No admins found'),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: admins.length,
          itemBuilder: (context, index) {
            final admin = admins[index];
            return _buildAdminCard(admin);
          },
        );
      },
    );
  }

  Widget _buildAdminCard(AdminUser admin) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        admin.fullName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        admin.email,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                if (admin.isSuperAdmin)
                  Chip(
                    label: Text('Super Admin'),
                    backgroundColor: Colors.amber.shade100,
                  ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Role',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      admin.role.name,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      admin.status,
                      style: TextStyle(
                        fontSize: 14,
                        color: admin.isActive ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (!admin.isSuperAdmin)
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: Icon(Icons.edit),
                      label: Text('Edit'),
                      onPressed: () => _showEditAdminDialog(admin),
                    ),
                    SizedBox(width: 8),
                    TextButton.icon(
                      icon: Icon(Icons.close, color: Colors.red),
                      label: Text('Deactivate'),
                      onPressed: () => _showDeactivateConfirmation(admin),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInviteAdminForm() {
    final rolesAsync = ref.watch(adminRolesProvider);
    final emailController = TextEditingController();
    final messageController = TextEditingController();
    String? selectedRoleId;

    return rolesAsync.when(
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Error loading roles: $error')),
      data: (roles) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Invite New Admin',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 24),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Admin Email',
                  hintText: 'admin@example.com',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Assign Role',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: roles.map((role) {
                  return DropdownMenuItem(
                    value: role.id,
                    child: Text(role.name),
                  );
                }).toList(),
                onChanged: (value) => selectedRoleId = value,
              ),
              SizedBox(height: 16),
              TextField(
                controller: messageController,
                decoration: InputDecoration(
                  labelText: 'Message (Optional)',
                  hintText: 'Welcome message to include in invitation email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: selectedRoleId != null
                      ? () => _sendInvitation(
                            emailController.text,
                            selectedRoleId!,
                            messageController.text,
                          )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: Text(
                    'Send Invitation',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdminRolesList() {
    final rolesAsync = ref.watch(adminRolesProvider);

    return rolesAsync.when(
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (roles) {
        return ListView.builder(
          itemCount: roles.length,
          itemBuilder: (context, index) {
            final role = roles[index];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              role.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              role.description,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        if (role.isSystemRole) Chip(label: Text('System Role')),
                      ],
                    ),
                    SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: role.permissions
                          .map((perm) => Chip(
                                label: Text(perm),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditAdminDialog(AdminUser admin) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Admin'),
          content: Text('Edit admin functionality coming soon'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showDeactivateConfirmation(AdminUser admin) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Deactivate Admin'),
          content:
              Text('Are you sure you want to deactivate ${admin.fullName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Implement deactivation
              },
              child: Text('Deactivate', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _sendInvitation(String email, String roleId, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Invitation sent to $email')),
    );
  }
}
