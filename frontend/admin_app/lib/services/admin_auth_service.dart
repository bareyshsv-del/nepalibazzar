import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
        '/api/v1/auth/admin/setup-super-admin',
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
        '/api/v1/auth/admin/login',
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
        '/api/v1/auth/admin/invitations/accept',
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
        await _dio.post('/api/v1/admin/logout');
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
      final request = GoogleAuthInitRequest(
        googleIdToken: googleIdToken,
        googleEmail: googleEmail,
        googleId: googleId,
        fullName: fullName,
      );

      final response = await _dio.post(
        '/api/v1/auth/admin/google/init',
        data: request.toJson(),
      );

      final responseData = GoogleAuthInitResponse.fromJson(response.data);

      // Create AdminSession from response
      final session = AdminSession(
        sessionToken: responseData.sessionToken,
        adminUserId: responseData.adminUserId,
        email: responseData.email,
        fullName: responseData.fullName ?? 'Admin User',
        role: 'ADMIN',
        permissions: [],
        isSuperAdmin: false,
        expiresAt: responseData.expiresAt,
      );

      await _saveSession(session);
      return session;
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
        '/api/v1/auth/admin/google/callback',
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
      // Parse from JSON string
      // This is a placeholder - implement proper JSON parsing
      return null;
    } catch (_) {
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
    // Save session data as JSON
    // TODO: Implement proper JSON serialization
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
  dio.options.baseUrl = 'http://localhost:8080';

  // Add interceptor to include session token in all requests
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Get session token from SharedPreferences
        final prefs = await ref.watch(sharedPreferencesProvider.future);
        final sessionToken = prefs.getString(_adminSessionKey);

        // Add Authorization header if token exists
        if (sessionToken != null && sessionToken.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $sessionToken';
        }

        return handler.next(options);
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
