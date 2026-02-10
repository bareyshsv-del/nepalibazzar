import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/admin_model.dart';

const String _adminSessionKey = 'admin_session_token';
const String _adminUserKey = 'admin_user_data';

class AdminAuthService {
  final Dio _dio;
  final SharedPreferences _prefs;

  AdminAuthService({required Dio dio, required SharedPreferences prefs})
      : _dio = dio,
        _prefs = prefs;

  /// Create super admin account (one-time setup)
  Future<AdminSession> createSuperAdmin({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final request = CreateSuperAdminRequest(
        email: email,
        password: password,
        fullName: fullName,
      );

      final response = await _dio.post(
        '/auth/admin/setup-super-admin',
        data: request.toJson(),
      );

      final session = AdminSession.fromJson(response.data);
      await _saveSession(session);
      return session;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Login as admin
  Future<AdminSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final request = AdminLoginRequest(
        email: email,
        password: password,
      );

      final response = await _dio.post(
        '/auth/admin/login',
        data: request.toJson(),
      );

      final session = AdminSession.fromJson(response.data);
      await _saveSession(session);
      return session;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Accept admin invitation with registration code
  Future<AdminSession> acceptInvitation({
    required String invitationCode,
    required String password,
    required String fullName,
  }) async {
    try {
      final request = AcceptAdminInvitationRequest(
        invitationCode: invitationCode,
        password: password,
        fullName: fullName,
      );

      final response = await _dio.post(
        '/auth/admin/invitations/accept',
        data: request.toJson(),
      );

      final session = AdminSession.fromJson(response.data);
      await _saveSession(session);
      return session;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Logout current admin session
  Future<void> logout() async {
    try {
      final token = _prefs.getString(_adminSessionKey);
      if (token != null) {
        _dio.options.headers['Authorization'] = 'Bearer $token';
        await _dio.post('/admin/logout');
      }
    } finally {
      await _clearSession();
    }
  }

  /// Authenticate with Google OAuth2 ID Token
  Future<AdminSession> googleAuthInit({
    required String googleIdToken,
    required String googleEmail,
    required String googleId,
    String? fullName,
  }) async {
    try {
      final Map<String, dynamic> request = {
        'google_id_token': googleIdToken,
        'google_email': googleEmail,
        'google_id': googleId,
        if (fullName != null) 'full_name': fullName,
      };

      final response = await _dio.post(
        '/auth/admin/google/init',
        data: request,
      );

      // Handle response - could be session object or setup required
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Check if this is a first-time setup requiring password
        if (data.containsKey('setup_required') &&
            data['setup_required'] == true) {
          throw Exception(
              'Setup required: ${data['message'] ?? 'Please complete account setup'}');
        }

        // Create AdminSession from response
        final session = AdminSession(
          sessionToken: data['session_token'] ?? data['token'] ?? '',
          adminUserId: data['admin_user_id'] ?? data['id'] ?? '',
          email: data['email'] ?? googleEmail,
          fullName: data['full_name'] ?? fullName ?? 'Admin User',
          role: data['role'] ?? 'ADMIN',
          permissions: List<String>.from(data['permissions'] ?? []),
          isSuperAdmin: data['is_super_admin'] ?? false,
          expiresAt: data['expires_at'] != null
              ? DateTime.parse(data['expires_at'])
              : DateTime.now().add(Duration(days: 30)),
        );

        await _saveSession(session);
        return session;
      } else {
        throw Exception('Google auth failed: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Complete Google OAuth2 callback flow
  Future<void> googleAuthCallback({
    required String authCode,
  }) async {
    try {
      _dio.options.headers['Content-Type'] = 'application/json';
      await _dio.post(
        '/auth/admin/google/callback',
        data: {'auth_code': authCode},
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get current admin session
  AdminSession? getCurrentSession() {
    final jsonString = _prefs.getString(_adminUserKey);
    if (jsonString == null) return null;
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      return AdminSession(
        sessionToken: data['sessionToken'] ?? '',
        adminUserId: data['adminUserId'] ?? '',
        email: data['email'] ?? '',
        fullName: data['fullName'] ?? 'Admin',
        role: data['role'] ?? 'ADMIN',
        permissions: List<String>.from(data['permissions'] ?? []),
        isSuperAdmin: data['isSuperAdmin'] ?? false,
        expiresAt: data['expiresAt'] != null
            ? DateTime.parse(data['expiresAt'])
            : DateTime.now(),
      );
    } catch (e) {
      print('Error parsing session: $e');
      return null;
    }
  }

  /// Get session token
  String? getSessionToken() {
    return _prefs.getString(_adminSessionKey);
  }

  /// Check if admin is logged in
  bool isLoggedIn() {
    return _prefs.getString(_adminSessionKey) != null;
  }

  /// Refresh session token
  Future<AdminSession> refreshSession() async {
    final currentSession = getCurrentSession();
    if (currentSession == null) {
      throw Exception('No active session');
    }

    // TODO: Implement token refresh endpoint
    throw UnimplementedError('Token refresh not yet implemented');
  }

  // Private methods

  Future<void> _saveSession(AdminSession session) async {
    await _prefs.setString(_adminSessionKey, session.sessionToken);
    // Save complete session as JSON
    final sessionJson = {
      'sessionToken': session.sessionToken,
      'adminUserId': session.adminUserId,
      'email': session.email,
      'fullName': session.fullName,
      'role': session.role,
      'permissions': session.permissions,
      'isSuperAdmin': session.isSuperAdmin,
      'expiresAt': session.expiresAt.toIso8601String(),
    };
    await _prefs.setString(_adminUserKey, jsonEncode(sessionJson));
  }

  Future<void> _clearSession() async {
    await _prefs.remove(_adminSessionKey);
    await _prefs.remove(_adminUserKey);
  }

  String _handleDioError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('error')) {
        return data['error'].toString();
      }
    }
    return e.message ?? 'An error occurred';
  }
}

// Service providers
final dioProvider = FutureProvider<Dio>((ref) async {
  final dio = Dio();
  dio.options.baseUrl = 'http://localhost:8081/api/v1';

  // Debug: Print the configured baseUrl
  print('🔧 Dio configured with baseUrl: ${dio.options.baseUrl}');

  // Add interceptor to include session token in all requests and log errors
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        print(
            '📡 API Request: ${options.method.toUpperCase()} ${options.path}');
        print('   Full URL: ${options.baseUrl}${options.path}');
        if (options.data != null) {
          print('   Request Body: ${options.data}');
        }

        // Get session token from SharedPreferences
        final prefs = await ref.watch(sharedPreferencesProvider.future);
        final sessionToken = prefs.getString(_adminSessionKey);

        // Add Authorization header if token exists
        if (sessionToken != null && sessionToken.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $sessionToken';
        }

        return handler.next(options);
      },
      onError: (DioException error, handler) {
        print('❌ API Error: ${error.response?.statusCode}');
        print('   Message: ${error.message}');
        print('   Response: ${error.response?.data}');
        return handler.next(error);
      },
    ),
  );

  return dio;
});

final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

final adminAuthServiceProvider = FutureProvider<AdminAuthService>((ref) async {
  final dio = await ref.watch(dioProvider.future);
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return AdminAuthService(dio: dio, prefs: prefs);
});

// Current admin session provider
final adminSessionProvider =
    StateNotifierProvider<AdminSessionNotifier, AdminSession?>((ref) {
  return AdminSessionNotifier(ref);
});

class AdminSessionNotifier extends StateNotifier<AdminSession?> {
  final Ref ref;

  AdminSessionNotifier(this.ref) : super(null);

  Future<void> login(String email, String password) async {
    final service = await ref.read(adminAuthServiceProvider.future);
    final session = await service.login(email: email, password: password);
    state = session;
  }

  Future<void> acceptInvitation(
    String code,
    String password,
    String fullName,
  ) async {
    final service = await ref.read(adminAuthServiceProvider.future);
    final session = await service.acceptInvitation(
      invitationCode: code,
      password: password,
      fullName: fullName,
    );
    state = session;
  }

  Future<void> googleAuthInit({
    required String googleIdToken,
    required String googleEmail,
    required String googleId,
    String? fullName,
  }) async {
    final service = await ref.read(adminAuthServiceProvider.future);
    final session = await service.googleAuthInit(
      googleIdToken: googleIdToken,
      googleEmail: googleEmail,
      googleId: googleId,
      fullName: fullName,
    );
    state = session;
  }

  Future<void> logout() async {
    final service = await ref.read(adminAuthServiceProvider.future);
    await service.logout();
    state = null;
  }

  void setSession(AdminSession session) {
    state = session;
  }
}
