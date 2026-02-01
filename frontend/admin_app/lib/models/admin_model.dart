import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_model.freezed.dart';
part 'admin_model.g.dart';

@freezed
class AdminRole with _$AdminRole {
  const factory AdminRole({
    required String id,
    required String name,
    required String description,
    required List<String> permissions,
    @Default(false) bool isSystemRole,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _AdminRole;

  factory AdminRole.fromJson(Map<String, dynamic> json) =>
      _$AdminRoleFromJson(json);
}

@freezed
class AdminUser with _$AdminUser {
  const factory AdminUser({
    required String id,
    required String userId,
    required String email,
    required String fullName,
    required AdminRole role,
    @Default(false) bool isSuperAdmin,
    @Default(true) bool isActive,
    @Default('ACTIVE') String status,
    DateTime? lastLoginAt,
    DateTime? invitedAt,
    // Google Auth fields
    String? googleId,
    String? googleEmail,
    @Default(false) bool googleAuth,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _AdminUser;

  factory AdminUser.fromJson(Map<String, dynamic> json) =>
      _$AdminUserFromJson(json);
}

@freezed
class AdminInvitation with _$AdminInvitation {
  const factory AdminInvitation({
    required String id,
    required String email,
    required AdminRole role,
    required String invitationCode,
    @Default('PENDING') String status,
    required DateTime expiresAt,
    DateTime? acceptedAt,
    required DateTime createdAt,
  }) = _AdminInvitation;

  factory AdminInvitation.fromJson(Map<String, dynamic> json) =>
      _$AdminInvitationFromJson(json);
}

@freezed
class AdminSession with _$AdminSession {
  const factory AdminSession({
    @JsonKey(name: 'session_token') required String sessionToken,
    @JsonKey(name: 'admin_user_id') required String adminUserId,
    required String email,
    @JsonKey(name: 'full_name') required String fullName,
    required String role,
    required List<String> permissions,
    @JsonKey(name: 'is_super_admin') @Default(false) bool isSuperAdmin,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _AdminSession;

  factory AdminSession.fromJson(Map<String, dynamic> json) =>
      _$AdminSessionFromJson(json);
}

@freezed
class AdminActivityLog with _$AdminActivityLog {
  const factory AdminActivityLog({
    required String id,
    required String activityType,
    required String description,
    String? resourceType,
    String? resourceId,
    @Default('SUCCESS') String status,
    required DateTime createdAt,
  }) = _AdminActivityLog;

  factory AdminActivityLog.fromJson(Map<String, dynamic> json) =>
      _$AdminActivityLogFromJson(json);
}

// Request/Response DTOs

class CreateSuperAdminRequest {
  final String email;
  final String password;
  final String fullName;

  CreateSuperAdminRequest({
    required this.email,
    required this.password,
    required this.fullName,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'full_name': fullName,
      };
}

class AdminLoginRequest {
  final String email;
  final String password;

  AdminLoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

class InviteAdminRequest {
  final String email;
  final String roleId;
  final String? message;

  InviteAdminRequest({
    required this.email,
    required this.roleId,
    this.message,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'role_id': roleId,
        if (message != null) 'message': message,
      };
}

class AcceptAdminInvitationRequest {
  final String invitationCode;
  final String password;
  final String fullName;

  AcceptAdminInvitationRequest({
    required this.invitationCode,
    required this.password,
    required this.fullName,
  });

  Map<String, dynamic> toJson() => {
        'invitation_code': invitationCode,
        'password': password,
        'full_name': fullName,
      };
}

class UpdateAdminRoleRequest {
  final String roleId;

  UpdateAdminRoleRequest({
    required this.roleId,
  });

  Map<String, dynamic> toJson() => {
        'role_id': roleId,
      };
}
// ============================================================================
// GOOGLE AUTH REQUEST/RESPONSE MODELS
// ============================================================================

class GoogleAuthInitRequest {
  final String googleIdToken;
  final String googleEmail;
  final String googleId;
  final String? fullName;

  GoogleAuthInitRequest({
    required this.googleIdToken,
    required this.googleEmail,
    required this.googleId,
    this.fullName,
  });

  Map<String, dynamic> toJson() => {
        'google_id_token': googleIdToken,
        'google_email': googleEmail,
        'google_id': googleId,
        if (fullName != null) 'full_name': fullName,
      };
}

class GoogleAuthInitResponse {
  final String sessionToken;
  final String adminUserId;
  final String email;
  final String? fullName;
  final DateTime expiresAt;
  final String authMethod; // 'google'

  GoogleAuthInitResponse({
    required this.sessionToken,
    required this.adminUserId,
    required this.email,
    this.fullName,
    required this.expiresAt,
    required this.authMethod,
  });

  factory GoogleAuthInitResponse.fromJson(Map<String, dynamic> json) {
    return GoogleAuthInitResponse(
      sessionToken: json['session_token'] ?? '',
      adminUserId: json['admin_user_id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'],
      expiresAt:
          DateTime.parse(json['expires_at'] ?? DateTime.now().toString()),
      authMethod: json['auth_method'] ?? 'google',
    );
  }
}
