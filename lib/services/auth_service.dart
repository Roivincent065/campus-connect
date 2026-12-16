import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

class AuthException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;
  final bool isNetworkError;

  const AuthException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  late final Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiV1BaseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  Future<String?> getToken() async {
    return _secureStorage.read(key: AppConfig.authTokenKey);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      final data = response.data['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      await _saveAuthData(token: token, user: user);
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? studentId,
  }) async {
    try {
      final payload = <String, dynamic>{
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
      if (studentId != null && studentId.trim().isNotEmpty) {
        payload['student_id'] = studentId.trim();
      }

      final response = await _dio.post('/auth/register', data: payload);
      final data = response.data['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      await _saveAuthData(token: token, user: user);
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        throw const AuthException('Not authenticated.', statusCode: 401);
      }

      final response = await _dio.get(
        '/auth/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final user = response.data['data'] as Map<String, dynamic>;
      await _saveAuthData(token: token, user: user);
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    String? studentId,
  }) async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        throw const AuthException('Not authenticated.', statusCode: 401);
      }

      final response = await _dio.put(
        '/auth/profile',
        data: {
          'name': name.trim(),
          'student_id': (studentId == null || studentId.trim().isEmpty)
              ? null
              : studentId.trim(),
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final user = response.data['data'] as Map<String, dynamic>;
      await _saveAuthData(token: token, user: user);
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        await _dio.post(
          '/auth/logout',
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
      }
    } catch (_) {
      // Ignore network/server errors during logout; always clear local data.
    } finally {
      await clearAuthData();
    }
  }

  Future<Map<String, dynamic>?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConfig.cachedUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveAuthData({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    await _secureStorage.write(key: AppConfig.authTokenKey, value: token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.cachedUserKey, jsonEncode(user));
  }

  Future<void> clearAuthData() async {
    await _secureStorage.delete(key: AppConfig.authTokenKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.cachedUserKey);
  }

  AuthException _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const AuthException(
        'Cannot connect to the server. Please check your internet connection.',
        isNetworkError: true,
      );
    }

    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String message = 'Authentication failed. Please try again.';
    final fieldErrors = <String, String>{};

    if (data is Map<String, dynamic>) {
      if (data['message'] is String) {
        message = data['message'] as String;
      }
      if (data['errors'] is Map<String, dynamic>) {
        final rawErrors = data['errors'] as Map<String, dynamic>;
        rawErrors.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            fieldErrors[key] = value.first.toString();
          } else if (value is String) {
            fieldErrors[key] = value;
          }
        });
      }
    }

    return AuthException(
      message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }
}
