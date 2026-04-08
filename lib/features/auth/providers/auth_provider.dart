import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/models/auth_model.dart';

// ── Auth state ──

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.error,
    this.userName,
    this.userEmail,
    this.profileRequired = false,
  });

  final AuthStatus status;
  final String? error;
  final String? userName;
  final String? userEmail;
  final bool profileRequired;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  String get userInitials {
    final name = userName ?? '';
    if (name.isEmpty) return 'SW';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
  }

  AuthState copyWith({
    AuthStatus? status,
    String? error,
    String? userName,
    String? userEmail,
    bool? profileRequired,
  }) => AuthState(
    status: status ?? this.status,
    error: error,
    userName: userName ?? this.userName,
    userEmail: userEmail ?? this.userEmail,
    profileRequired: profileRequired ?? this.profileRequired,
  );
}

// ── Provider ──

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(apiClientProvider));
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._api) : super(const AuthState()) {
    _api.onAuthExpired = _onAuthExpired;
    _init();
  }

  final ApiClient _api;
  final _storage = const FlutterSecureStorage();

  void _onAuthExpired() {
    if (mounted) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> _init() async {
    final token = await _storage.read(key: AppConstants.accessTokenKey);
    if (token == null) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }
    // Token exists — try to fetch the user profile to validate session
    try {
      final data = await _api.getProfile();
      // The profile response may contain user name info
      final name =
          data['name'] as String? ?? await _storage.read(key: 'user_name');
      final email =
          data['email'] as String? ?? await _storage.read(key: 'user_email');
      state = state.copyWith(
        status: AuthStatus.authenticated,
        userName: name,
        userEmail: email,
        error: null,
        profileRequired: false,
      );
    } catch (e) {
      if (e is ApiException && e.isUnauthorized) {
        await _storage.deleteAll();
        state = state.copyWith(status: AuthStatus.unauthenticated);
      } else if (e is ApiException && e.isNotFound) {
        // Profile doesn't exist yet, we still have a valid user session
        final name = await _storage.read(key: 'user_name');
        final email = await _storage.read(key: 'user_email');
        state = state.copyWith(
          status: AuthStatus.authenticated,
          userName: name,
          userEmail: email,
          profileRequired: true,
          error: null,
        );
      } else {
        // Network error — still treat as authenticated (offline support),
        // we conservatively assume they might need profile setup if we can't tell,
        // but to not block offline usage inappropriately, rely on cached logic or just set as false (assume ok until known).
        final name = await _storage.read(key: 'user_name');
        final email = await _storage.read(key: 'user_email');
        state = state.copyWith(
          status: AuthStatus.authenticated,
          userName: name,
          userEmail: email,
        );
      }
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      final data = await _api.login(email: email, password: password);
      final tokens = AuthTokens.fromJson(data);
      await _storeTokens(tokens);

      final name = data['user']?['name'] as String? ?? data['name'] as String?;
      if (name != null) await _storage.write(key: 'user_name', value: name);
      await _storage.write(key: 'user_email', value: email);

      final profileRequired = data['profile_required'] as bool? ?? false;

      state = state.copyWith(
        status: AuthStatus.authenticated,
        userName: name,
        userEmail: email,
        error: null,
        profileRequired: profileRequired,
      );
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
      rethrow;
    } on NetworkException catch (e) {
      state = state.copyWith(error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(error: 'Unexpected error: $e');
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String name,
    required String password,
  }) async {
    try {
      final data = await _api.register(
        email: email,
        name: name,
        password: password,
      );
      final tokens = AuthTokens.fromJson(data);
      await _storeTokens(tokens);

      final nameData = data['user']?['name'] as String? ?? name;
      await _storage.write(key: 'user_name', value: nameData);
      await _storage.write(key: 'user_email', value: email);

      final profileRequired = data['profile_required'] as bool? ?? false;

      state = state.copyWith(
        status: AuthStatus.authenticated,
        userName: nameData,
        userEmail: email,
        error: null,
        profileRequired: profileRequired,
      );
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
      rethrow;
    } on NetworkException catch (e) {
      state = state.copyWith(error: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(error: 'Unexpected error: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() => state = state.copyWith(error: null);

  void markProfileComplete() => state = state.copyWith(profileRequired: false);

  Future<void> _storeTokens(AuthTokens tokens) async {
    await _storage.write(
      key: AppConstants.accessTokenKey,
      value: tokens.accessToken,
    );
    await _storage.write(
      key: AppConstants.refreshTokenKey,
      value: tokens.refreshToken,
    );
  }
}
