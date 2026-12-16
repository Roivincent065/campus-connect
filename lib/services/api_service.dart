import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/announcement.dart';
import '../models/event.dart';
import '../models/notification.dart';
import '../models/schedule.dart';

class ApiServiceException implements Exception {
  final String message;
  final int? statusCode;

  const ApiServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  static VoidCallback? onUnauthorized;

  late final Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  ApiService._internal() {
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

    _dio.interceptors.add(_AuthInterceptor(_secureStorage));
  }

  Dio get dio => _dio;

  Future<List<Announcement>> getAnnouncements({
    String? category,
    bool? pinned,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (pinned == true) {
        queryParams['pinned'] = true;
      }

      final response = await _dio.get(
        '/announcements',
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final data = response.data['data'] as List<dynamic>? ?? const [];
      return data
          .map((item) => Announcement.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<CampusEvent>> getEvents({
    String? category,
    String? status,
    bool? free,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (free == true) {
        queryParams['free'] = true;
      }

      final response = await _dio.get(
        '/events',
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final data = response.data['data'] as List<dynamic>? ?? const [];
      return data
          .map((item) => CampusEvent.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> rsvpEvent(int eventId) async {
    try {
      final response = await _dio.post('/events/$eventId/rsvp');
      return (response.data['message'] as String?) ??
          'RSVP confirmed successfully.';
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ScheduleData> getSchedule({String? day}) async {
    try {
      final response = await _dio.get(
        '/schedules',
        queryParameters: day != null ? {'day': day} : null,
      );
      final data = response.data['data'] as Map<String, dynamic>? ?? const {};
      return ScheduleData.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getNotifications({
    bool? unreadOnly,
    String? type,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (unreadOnly == true) {
        queryParams['unread'] = true;
      }
      if (type != null && type.isNotEmpty) {
        queryParams['type'] = type;
      }

      final response = await _dio.get(
        '/notifications',
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final data = response.data['data'] as Map<String, dynamic>? ?? const {};
      final rawList = (data['notifications'] as List<dynamic>?) ?? const [];
      final notifications = rawList
          .map((item) => AppNotification.fromJson(item as Map<String, dynamic>))
          .toList();
      final unreadCount = (data['unread_count'] as num?)?.toInt() ?? 0;

      return {
        'unread_count': unreadCount,
        'notifications': notifications,
      };
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AppNotification> markNotificationAsRead(int id) async {
    try {
      final response = await _dio.patch('/notifications/$id/read');
      final data = response.data['data'] as Map<String, dynamic>;
      return AppNotification.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiServiceException _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const ApiServiceException(
        'Unable to reach CampusConnect server. Please check your connection.',
      );
    }
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String message = 'Something went wrong. Please try again.';
    if (data is Map<String, dynamic> && data['message'] is String) {
      message = data['message'] as String;
    } else if (statusCode == 403) {
      message = 'You do not have permission to perform this action.';
    } else if (statusCode == 404) {
      message = 'The requested resource was not found.';
    }
    return ApiServiceException(message, statusCode: statusCode);
  }
}

class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;

  _AuthInterceptor(this._storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: AppConfig.authTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await _storage.delete(key: AppConfig.authTokenKey);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConfig.cachedUserKey);
      ApiService.onUnauthorized?.call();
    }
    handler.next(err);
  }
}
