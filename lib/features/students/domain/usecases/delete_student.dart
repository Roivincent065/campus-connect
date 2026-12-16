import '../repositories/student_repository.dart';

class DeleteStudentUseCase {
  final StudentRepository _repository;

  const DeleteStudentUseCase(this._repository);

  Future<void> call(int id) {
    return _repository.deleteStudent(id);
  }
}
