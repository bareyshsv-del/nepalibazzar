import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_model.dart';
import 'admin_auth_service.dart';

class AdminManagementService {
  final Dio _dio;

  AdminManagementService({required Dio dio}) : _dio = dio;

  /// Get all admin roles
  Future<List<AdminRole>> getAdminRoles() async {
    try {
      final response = await _dio.get('/api/v1/admin/roles');
      final roles = (response.data['roles'] as List?)
              ?.map((json) => AdminRole.fromJson(json as Map<String, dynamic>))
              .toList() ??
          [];
      return roles;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Invite a new admin
  Future<AdminInvitation> inviteAdmin({
    required String email,
    required String roleId,
    String? message,
  }) async {
    try {
      final request = InviteAdminRequest(
        email: email,
        roleId: roleId,
        message: message,
      );

      final response = await _dio.post(
        '/api/v1/admin/admins/invite',
        data: request.toJson(),
      );

      return AdminInvitation.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all admins
  Future<List<AdminUser>> listAdmins({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/admin/admins',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      final admins = (response.data['admins'] as List?)
              ?.map((json) => AdminUser.fromJson(json as Map<String, dynamic>))
              .toList() ??
          [];
      return admins;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get admin details
  Future<AdminUser> getAdminDetails(String adminId) async {
    try {
      final response = await _dio.get('/api/v1/admin/admins/$adminId');
      return AdminUser.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Update admin role
  Future<AdminUser> updateAdminRole(
    String adminId,
    String roleId,
  ) async {
    try {
      final request = UpdateAdminRoleRequest(roleId: roleId);
      final response = await _dio.put(
        '/api/v1/admin/admins/$adminId/role',
        data: request.toJson(),
      );
      return AdminUser.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Deactivate admin
  Future<void> deactivateAdmin(
    String adminId, {
    required String reason,
  }) async {
    try {
      await _dio.post(
        '/api/v1/admin/admins/$adminId/deactivate',
        data: {'reason': reason},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get admin activity logs
  Future<List<AdminActivityLog>> getAdminActivityLogs(
    String adminId, {
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/admin/admins/$adminId/activity-logs',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      final logs = (response.data['logs'] as List?)
              ?.map((json) =>
                  AdminActivityLog.fromJson(json as Map<String, dynamic>))
              .toList() ??
          [];
      return logs;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('error')) {
        return data['error'].toString();
      }
    }
    return e.message ?? 'An error occurred';
  }
}

// Providers
final adminManagementServiceProvider = FutureProvider((ref) async {
  final dio = await ref.watch(dioProvider.future);
  return AdminManagementService(dio: dio);
});

// Admin roles provider
final adminRolesProvider = FutureProvider((ref) async {
  final service = await ref.watch(adminManagementServiceProvider.future);
  return await service.getAdminRoles();
});

// Admin users list provider
final adminUsersProvider = FutureProvider((ref) async {
  final service = await ref.watch(adminManagementServiceProvider.future);
  return await service.listAdmins();
});

// Admin details provider
final adminDetailsProvider = FutureProvider.family((ref, String adminId) async {
  final service = await ref.watch(adminManagementServiceProvider.future);
  return await service.getAdminDetails(adminId);
});

// Admin activity logs provider
final adminActivityLogsProvider =
    FutureProvider.family((ref, String adminId) async {
  final service = await ref.watch(adminManagementServiceProvider.future);
  return await service.getAdminActivityLogs(adminId);
});
