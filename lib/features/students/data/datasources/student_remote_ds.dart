import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/student_model.dart';

class PaginatedStudentModels {
  final List<StudentModel> students;
  final int currentPage;
  final int lastPage;
  final int total;

  const PaginatedStudentModels({
    required this.students,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });
}

abstract class StudentRemoteDataSource {
  Future<PaginatedStudentModels> getStudents({
    int page = 1,
    String? search,
    int perPage = ApiConstants.defaultPerPage,
  });

  Future<StudentModel> getStudent(int id);

  Future<StudentModel> createStudent({
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  });

  Future<StudentModel> updateStudent({
    required int id,
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  });

  Future<void> deleteStudent(int id);
}

class StudentRemoteDataSourceImpl implements StudentRemoteDataSource {
  final DioClient _client;

  StudentRemoteDataSourceImpl(this._client);

  @override
  Future<PaginatedStudentModels> getStudents({
    int page = 1,
    String? search,
    int perPage = ApiConstants.defaultPerPage,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final response = await _client.dio.get(
        ApiConstants.studentsEndpoint,
        queryParameters: queryParams,
      );

      final body = response.data as Map<String, dynamic>;
      final rawList = (body['data'] as List<dynamic>?) ?? const [];
      final meta = (body['meta'] as Map<String, dynamic>?) ?? const {};

      final models = rawList
          .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return PaginatedStudentModels(
        students: models,
        currentPage: (meta['current_page'] as num?)?.toInt() ?? page,
        lastPage: (meta['last_page'] as num?)?.toInt() ?? page,
        total: (meta['total'] as num?)?.toInt() ?? models.length,
      );
    } on DioException catch (e) {
      throw _client.mapDioError(e);
    }
  }

  @override
  Future<StudentModel> getStudent(int id) async {
    try {
      final response = await _client.dio.get('${ApiConstants.studentsEndpoint}/$id');
      final data = response.data['data'] as Map<String, dynamic>;
      return StudentModel.fromJson(data);
    } on DioException catch (e) {
      throw _client.mapDioError(e);
    }
  }

  @override
  Future<StudentModel> createStudent({
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.studentsEndpoint,
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'course': course.trim(),
          'year_level': yearLevel,
          'student_number': (studentNumber == null || studentNumber.trim().isEmpty)
              ? null
              : studentNumber.trim(),
        },
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return StudentModel.fromJson(data);
    } on DioException catch (e) {
      throw _client.mapDioError(e);
    }
  }

  @override
  Future<StudentModel> updateStudent({
    required int id,
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) async {
    try {
      final response = await _client.dio.put(
        '${ApiConstants.studentsEndpoint}/$id',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'course': course.trim(),
          'year_level': yearLevel,
          'student_number': (studentNumber == null || studentNumber.trim().isEmpty)
              ? null
              : studentNumber.trim(),
        },
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return StudentModel.fromJson(data);
    } on DioException catch (e) {
      throw _client.mapDioError(e);
    }
  }

  @override
  Future<void> deleteStudent(int id) async {
    try {
      await _client.dio.delete('${ApiConstants.studentsEndpoint}/$id');
    } on DioException catch (e) {
      throw _client.mapDioError(e);
    }
  }
}
