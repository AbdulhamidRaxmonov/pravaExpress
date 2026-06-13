import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';

// Auth state
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final _storage = const FlutterSecureStorage();
  final _api = ApiClient.instance;

  AuthNotifier() : super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    final userData = await _storage.read(key: AppConstants.userKey);

    if (token != null && userData != null) {
      try {
        final user = UserModel.fromJson(jsonDecode(userData));
        state = state.copyWith(user: user, isAuthenticated: true);
        // Refresh user data
        await _refreshUser();
      } catch (_) {
        state = state.copyWith(isAuthenticated: false);
      }
    }
  }

  Future<void> _refreshUser() async {
    try {
      final res = await _api.getMe();
      if (res['success'] == true) {
        final user = UserModel.fromJson(res['data']);
        await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
        state = state.copyWith(user: user, isAuthenticated: true);
      }
    } catch (_) {}
  }

  Future<bool> login(String phone, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.login(phone, password);
      if (res['success'] == true) {
        final token = res['data']['token'];
        final user = UserModel.fromJson(res['data']['user']);
        await _storage.write(key: AppConstants.tokenKey, value: token);
        await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
        return true;
      }
      state = state.copyWith(
        isLoading: false,
        error: res['message'] ?? 'Xatolik',
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Server bilan bog\'lanib bo\'lmadi');
      return false;
    }
  }

  Future<bool> register(String name, String phone, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.register({
        'name': name,
        'phone': phone,
        'password': password,
        'password_confirmation': password,
      });
      if (res['success'] == true) {
        final token = res['data']['token'];
        final user = UserModel.fromJson(res['data']['user']);
        await _storage.write(key: AppConstants.tokenKey, value: token);
        await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
        return true;
      }
      state = state.copyWith(
        isLoading: false,
        error: res['message'] ?? 'Xatolik',
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Server bilan bog\'lanib bo\'lmadi');
      return false;
    }
  }

  Future<void> logout() async {
    try { await _api.logout(); } catch (_) {}
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.userKey);
    state = const AuthState();
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.updateProfile(data);
      if (res['success'] == true) {
        final user = UserModel.fromJson(res['data']);
        await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
        state = state.copyWith(user: user, isLoading: false);
        return true;
      }
      state = state.copyWith(isLoading: false, error: res['message']);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
