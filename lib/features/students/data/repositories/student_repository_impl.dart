import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/student_repository.dart';
import '../datasources/student_local_ds.dart';
import '../datasources/student_remote_ds.dart';

class StudentRepositoryImpl implements StudentRepository {
  final StudentRemoteDataSource _remoteDataSource;
  final StudentLocalDataSource _localDataSource;

  StudentRepositoryImpl({
    required StudentRemoteDataSource remoteDataSource,
    required StudentLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<PaginatedStudents> getStudents({
    int page = 1,
    String? search,
    int perPage = 15,
  }) async {
    try {
      final remote = await _remoteDataSource.getStudents(
        page: page,
        search: search,
        perPage: perPage,
      );

      // Cache page 1 results when not filtering by search
      if (page == 1 && (search == null || search.trim().isEmpty)) {
        await _localDataSource.cacheStudents(remote.students);
      }

      return PaginatedStudents(
        students: remote.students.map((m) => m.toEntity()).toList(),
        currentPage: remote.currentPage,
        lastPage: remote.lastPage,
        total: remote.total,
        isFromCache: false,
      );
    } on NetworkException {
      if (page == 1) {
        final cached = await _localDataSource.getCachedStudents();
        if (cached.isNotEmpty) {
          final filtered = (search != null && search.trim().isNotEmpty)
              ? cached.where((s) {
                  final q = search.trim().toLowerCase();
                  return s.name.toLowerCase().contains(q) ||
                      s.email.toLowerCase().contains(q) ||
                      s.course.toLowerCase().contains(q) ||
                      (s.studentNumber?.toLowerCase().contains(q) ?? false);
                }).toList()
              : cached;

          return PaginatedStudents(
            students: filtered.map((m) => m.toEntity()).toList(),
            currentPage: 1,
            lastPage: 1,
            total: filtered.length,
            isFromCache: true,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<Student> getStudent(int id) async {
    final model = await _remoteDataSource.getStudent(id);
    await _localDataSource.upsertStudent(model);
    return model.toEntity();
  }

  @override
  Future<Student> createStudent({
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) async {
    final model = await _remoteDataSource.createStudent(
      name: name,
      email: email,
      course: course,
      yearLevel: yearLevel,
      studentNumber: studentNumber,
    );
    await _localDataSource.upsertStudent(model);
    return model.toEntity();
  }

  @override
  Future<Student> updateStudent({
    required int id,
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) async {
    final model = await _remoteDataSource.updateStudent(
      id: id,
      name: name,
      email: email,
      course: course,
      yearLevel: yearLevel,
      studentNumber: studentNumber,
    );
    await _localDataSource.upsertStudent(model);
    return model.toEntity();
  }

  @override
  Future<void> deleteStudent(int id) async {
    await _remoteDataSource.deleteStudent(id);
    await _localDataSource.deleteCachedStudent(id);
  }
}
