import '../entities/student.dart';
import '../repositories/student_repository.dart';

class CreateStudentUseCase {
  final StudentRepository _repository;

  const CreateStudentUseCase(this._repository);

  Future<Student> call({
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) {
    return _repository.createStudent(
      name: name,
      email: email,
      course: course,
      yearLevel: yearLevel,
      studentNumber: studentNumber,
    );
  }
}
