import '../entities/student.dart';
import '../repositories/student_repository.dart';

class GetStudentsUseCase {
  final StudentRepository _repository;

  const GetStudentsUseCase(this._repository);

  Future<PaginatedStudents> call({
    int page = 1,
    String? search,
    int perPage = 15,
  }) {
    return _repository.getStudents(
      page: page,
      search: search,
      perPage: perPage,
    );
  }
}
