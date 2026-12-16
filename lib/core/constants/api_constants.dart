import '../../config.dart';

class ApiConstants {
  ApiConstants._();

  static String get baseUrl => AppConfig.apiBaseUrl;
  static const String studentsEndpoint = '/students';
  static const String authTokenKey = AppConfig.authTokenKey;
  static const String studentsCacheBox = 'students_cache';
  static const int defaultPerPage = 15;
}
