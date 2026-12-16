import '../entities/student.dart';

abstract class StudentRepository {
  Future<PaginatedStudents> getStudents({
    int page = 1,
    String? search,
    int perPage = 15,
  });

  Future<Student> getStudent(int id);

  Future<Student> createStudent({
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  });

  Future<Student> updateStudent({
    required int id,
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  });

  Future<void> deleteStudent(int id);
}
