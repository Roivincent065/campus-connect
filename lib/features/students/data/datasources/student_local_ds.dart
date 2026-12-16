import 'package:hive/hive.dart';

import '../models/student_model.dart';

abstract class StudentLocalDataSource {
  Future<List<StudentModel>> getCachedStudents();
  Future<void> cacheStudents(List<StudentModel> students);
  Future<void> upsertStudent(StudentModel student);
  Future<void> deleteCachedStudent(int id);
  Future<void> clearCache();
}

class StudentLocalDataSourceImpl implements StudentLocalDataSource {
  final Box<StudentModel> _box;

  StudentLocalDataSourceImpl(this._box);

  @override
  Future<List<StudentModel>> getCachedStudents() async {
    return _box.values.toList();
  }

  @override
  Future<void> cacheStudents(List<StudentModel> students) async {
    await _box.clear();
    final map = <int, StudentModel>{
      for (final student in students) student.id: student,
    };
    await _box.putAll(map);
  }

  @override
  Future<void> upsertStudent(StudentModel student) async {
    await _box.put(student.id, student);
  }

  @override
  Future<void> deleteCachedStudent(int id) async {
    await _box.delete(id);
  }

  @override
  Future<void> clearCache() async {
    await _box.clear();
  }
}
