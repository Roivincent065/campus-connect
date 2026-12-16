import '../entities/student.dart';
import '../repositories/student_repository.dart';

class UpdateStudentUseCase {
  final StudentRepository _repository;

  const UpdateStudentUseCase(this._repository);

  Future<Student> call({
    required int id,
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) {
    return _repository.updateStudent(
      id: id,
      name: name,
      email: email,
      course: course,
      yearLevel: yearLevel,
      studentNumber: studentNumber,
    );
  }
}
