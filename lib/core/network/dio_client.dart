import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config.dart';
import '../../services/api_service.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';

class DioClient {
  late final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  DioClient({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(key: ApiConstants.authTokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _secureStorage.delete(key: ApiConstants.authTokenKey);
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove(AppConfig.cachedUserKey);
            ApiService.onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  AppException mapDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const NetworkException();
    }

    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String message = 'Something went wrong. Please try again.';
    if (data is Map<String, dynamic> && data['message'] is String) {
      message = data['message'] as String;
    }

    if (statusCode == 401) {
      return UnauthorizedException(message);
    }
    if (statusCode == 404) {
      return NotFoundException(message);
    }
    if (statusCode == 422) {
      final fieldErrors = <String, String>{};
      if (data is Map<String, dynamic> && data['errors'] is Map<String, dynamic>) {
        final raw = data['errors'] as Map<String, dynamic>;
        raw.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            fieldErrors[key] = value.first.toString();
          } else if (value is String) {
            fieldErrors[key] = value;
          }
        });
      }
      return ValidationException(message, fieldErrors: fieldErrors);
    }

    return ServerException(message, statusCode);
  }
}
