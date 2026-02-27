// lib/core/services/auth_provider.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import 'api_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserProfile? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.error,
  });

  AuthState copyWith({AuthStatus? status, UserProfile? user, String? error}) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        error: error,
      );
}

class AuthProvider extends ChangeNotifier {
  final FlutterSecureStorage _storage;
  late final ApiService _api;

  AuthState _state = const AuthState();
  AuthState get state => _state;

  UserProfile? get user => _state.user;
  bool get isAuthenticated => _state.status == AuthStatus.authenticated;

  AuthProvider(this._storage) {
    _api = ApiService(_storage);
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      if (token != null) {
        final userJson = await _storage.read(key: AppConstants.userKey);
        if (userJson != null) {
          final user = UserProfile.fromJson(jsonDecode(userJson));
          _state = _state.copyWith(status: AuthStatus.authenticated, user: user);
          notifyListeners();
          // Refresh user data in background
          _refreshUser();
        } else {
          await _fetchAndStoreUser();
        }
      } else {
        _state = _state.copyWith(status: AuthStatus.unauthenticated);
        notifyListeners();
      }
    } catch (_) {
      _state = _state.copyWith(status: AuthStatus.unauthenticated);
      notifyListeners();
    }
  }

  Future<void> _fetchAndStoreUser() async {
    try {
      final user = await _api.getMe();
      await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
      _state = _state.copyWith(status: AuthStatus.authenticated, user: user);
      notifyListeners();
    } catch (_) {
      _state = _state.copyWith(status: AuthStatus.unauthenticated);
      notifyListeners();
    }
  }

  Future<void> _refreshUser() async {
    try {
      final user = await _api.getMe();
      await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
      _state = _state.copyWith(user: user);
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> login(String email, String password) async {
    try {
      _state = _state.copyWith(error: null);
      final tokens = await _api.login(LoginRequest(email: email, password: password));
      await _storage.write(key: AppConstants.tokenKey, value: tokens.access);
      await _storage.write(key: AppConstants.refreshTokenKey, value: tokens.refresh);
      await _fetchAndStoreUser();
      return true;
    } catch (e) {
      _state = _state.copyWith(
        status: AuthStatus.unauthenticated,
        error: _parseError(e),
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(RegisterRequest req) async {
    try {
      _state = _state.copyWith(error: null);
      await _api.register(req);
      return await login(req.email, req.password);
    } catch (e) {
      _state = _state.copyWith(error: _parseError(e));
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final refresh = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refresh != null) await _api.logout(refresh);
    } catch (_) {}
    await _storage.deleteAll();
    _state = const AuthState(status: AuthStatus.unauthenticated);
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e is DioException) {
      if (e.response?.statusCode == 401) return 'Invalid email or password';
      
      // Try to parse validation errors from 400 response
      if (e.response?.statusCode == 400 && e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map) {
          // Flatten standard DRF error response
          final buffer = StringBuffer();
          data.forEach((key, value) {
            if (value is List) {
              buffer.writeln('$key: ${value.join(", ")}');
            } else {
              buffer.writeln('$key: $value');
            }
          });
          return buffer.toString().trim();
        }
      }
      
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.receiveTimeout ||
          e.error.toString().contains('SocketException')) {
        return 'No internet connection';
      }
    }
    
    return 'Something went wrong. Please try again.';
  }

  ApiService get apiService => _api;
}
