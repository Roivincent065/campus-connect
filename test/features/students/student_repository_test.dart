import 'package:campus_connect/core/errors/app_exception.dart';
import 'package:campus_connect/features/students/data/datasources/student_local_ds.dart';
import 'package:campus_connect/features/students/data/datasources/student_remote_ds.dart';
import 'package:campus_connect/features/students/data/models/student_model.dart';
import 'package:campus_connect/features/students/data/repositories/student_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'student_repository_test.mocks.dart';

@GenerateMocks([StudentRemoteDataSource, StudentLocalDataSource])
void main() {
  late MockStudentRemoteDataSource mockRemote;
  late MockStudentLocalDataSource mockLocal;
  late StudentRepositoryImpl repository;

  final sampleModels = [
    StudentModel(
      id: 1,
      name: 'Maria Clara',
      email: 'maria@campusconnect.edu',
      course: 'BS Computer Science',
      yearLevel: 3,
      studentNumber: '2023-00101',
    ),
    StudentModel(
      id: 2,
      name: 'Juan Reyes',
      email: 'juan@campusconnect.edu',
      course: 'BS Information Technology',
      yearLevel: 2,
      studentNumber: '2024-00202',
    ),
  ];

  setUp(() {
    mockRemote = MockStudentRemoteDataSource();
    mockLocal = MockStudentLocalDataSource();
    repository = StudentRepositoryImpl(
      remoteDataSource: mockRemote,
      localDataSource: mockLocal,
    );
  });

  group('StudentRepositoryImpl.getStudents', () {
    test('fetches from remote and caches page 1 results locally', () async {
      when(mockRemote.getStudents(page: 1, search: null, perPage: 15))
          .thenAnswer(
        (_) async => PaginatedStudentModels(
          students: sampleModels,
          currentPage: 1,
          lastPage: 2,
          total: 25,
        ),
      );
      when(mockLocal.cacheStudents(sampleModels)).thenAnswer((_) async {});

      final result = await repository.getStudents(page: 1);

      expect(result.students.length, 2);
      expect(result.students.first.name, 'Maria Clara');
      expect(result.isFromCache, isFalse);
      expect(result.hasMore, isTrue);

      verify(mockRemote.getStudents(page: 1, search: null, perPage: 15))
          .called(1);
      verify(mockLocal.cacheStudents(sampleModels)).called(1);
    });

    test('falls back to stale Hive cache on NetworkException for page 1',
        () async {
      when(mockRemote.getStudents(page: 1, search: null, perPage: 15))
          .thenThrow(const NetworkException());
      when(mockLocal.getCachedStudents()).thenAnswer((_) async => sampleModels);

      final result = await repository.getStudents(page: 1);

      expect(result.students.length, 2);
      expect(result.isFromCache, isTrue);
      expect(result.hasMore, isFalse);

      verify(mockLocal.getCachedStudents()).called(1);
    });

    test('rethrows NetworkException when offline cache is empty', () async {
      when(mockRemote.getStudents(page: 1, search: null, perPage: 15))
          .thenThrow(const NetworkException());
      when(mockLocal.getCachedStudents()).thenAnswer((_) async => []);

      await expectLater(
        repository.getStudents(page: 1),
        throwsA(isA<NetworkException>()),
      );

      verify(mockLocal.getCachedStudents()).called(1);
    });
  });

  group('StudentRepositoryImpl.deleteStudent', () {
    test('deletes from remote and removes from local cache', () async {
      when(mockRemote.deleteStudent(1)).thenAnswer((_) async {});
      when(mockLocal.deleteCachedStudent(1)).thenAnswer((_) async {});

      await repository.deleteStudent(1);

      verify(mockRemote.deleteStudent(1)).called(1);
      verify(mockLocal.deleteCachedStudent(1)).called(1);
    });
  });
}
