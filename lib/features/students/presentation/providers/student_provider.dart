import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/student_local_ds.dart';
import '../../data/datasources/student_remote_ds.dart';
import '../../data/models/student_model.dart';
import '../../data/repositories/student_repository_impl.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/student_repository.dart';
import '../../domain/usecases/create_student.dart';
import '../../domain/usecases/delete_student.dart';
import '../../domain/usecases/get_students.dart';
import '../../domain/usecases/update_student.dart';

// ── Dependency Injection Providers ─────────────────────────────────────────

final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final studentRemoteDataSourceProvider = Provider<StudentRemoteDataSource>(
  (ref) => StudentRemoteDataSourceImpl(ref.watch(dioClientProvider)),
);

final studentLocalDataSourceProvider = Provider<StudentLocalDataSource>((ref) {
  final box = Hive.box<StudentModel>(ApiConstants.studentsCacheBox);
  return StudentLocalDataSourceImpl(box);
});

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepositoryImpl(
    remoteDataSource: ref.watch(studentRemoteDataSourceProvider),
    localDataSource: ref.watch(studentLocalDataSourceProvider),
  );
});

final getStudentsUseCaseProvider = Provider<GetStudentsUseCase>(
  (ref) => GetStudentsUseCase(ref.watch(studentRepositoryProvider)),
);

final createStudentUseCaseProvider = Provider<CreateStudentUseCase>(
  (ref) => CreateStudentUseCase(ref.watch(studentRepositoryProvider)),
);

final updateStudentUseCaseProvider = Provider<UpdateStudentUseCase>(
  (ref) => UpdateStudentUseCase(ref.watch(studentRepositoryProvider)),
);

final deleteStudentUseCaseProvider = Provider<DeleteStudentUseCase>(
  (ref) => DeleteStudentUseCase(ref.watch(studentRepositoryProvider)),
);

// ── Student List State & Notifier ──────────────────────────────────────────

class StudentListState {
  final List<Student> students;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final int lastPage;
  final int total;
  final String searchQuery;
  final bool isFromCache;

  const StudentListState({
    this.students = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.searchQuery = '',
    this.isFromCache = false,
  });

  bool get hasMore => !isFromCache && currentPage < lastPage;

  StudentListState copyWith({
    List<Student>? students,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    int? currentPage,
    int? lastPage,
    int? total,
    String? searchQuery,
    bool? isFromCache,
  }) {
    return StudentListState(
      students: students ?? this.students,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      searchQuery: searchQuery ?? this.searchQuery,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

class StudentListNotifier extends Notifier<StudentListState> {
  @override
  StudentListState build() => const StudentListState();

  Future<void> fetchStudents({String? search}) async {
    final query = search ?? state.searchQuery;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      searchQuery: query,
    );

    try {
      final result = await ref.read(getStudentsUseCaseProvider)(
        page: 1,
        search: query.isEmpty ? null : query,
      );
      state = state.copyWith(
        students: result.students,
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        total: result.total,
        isFromCache: result.isFromCache,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final nextPage = state.currentPage + 1;
      final result = await ref.read(getStudentsUseCaseProvider)(
        page: nextPage,
        search: state.searchQuery.isEmpty ? null : state.searchQuery,
      );

      final existingIds = state.students.map((s) => s.id).toSet();
      final merged = [
        ...state.students,
        ...result.students.where((s) => !existingIds.contains(s.id)),
      ];

      state = state.copyWith(
        students: merged,
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        total: result.total,
        isFromCache: result.isFromCache,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  Future<Student> createStudent({
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) async {
    final created = await ref.read(createStudentUseCaseProvider)(
      name: name,
      email: email,
      course: course,
      yearLevel: yearLevel,
      studentNumber: studentNumber,
    );

    state = state.copyWith(
      students: [created, ...state.students],
      total: state.total + 1,
      clearError: true,
    );
    return created;
  }

  Future<Student> updateStudent({
    required int id,
    required String name,
    required String email,
    required String course,
    required int yearLevel,
    String? studentNumber,
  }) async {
    final updated = await ref.read(updateStudentUseCaseProvider)(
      id: id,
      name: name,
      email: email,
      course: course,
      yearLevel: yearLevel,
      studentNumber: studentNumber,
    );

    final updatedList = state.students
        .map((s) => s.id == id ? updated : s)
        .toList();

    state = state.copyWith(
      students: updatedList,
      clearError: true,
    );
    return updated;
  }

  /// Optimistic delete with automatic rollback on failure.
  Future<void> deleteStudent(int id) async {
    final previousStudents = List<Student>.from(state.students);
    final previousTotal = state.total;

    state = state.copyWith(
      students: state.students.where((s) => s.id != id).toList(),
      total: (state.total - 1).clamp(0, state.total),
      clearError: true,
    );

    try {
      await ref.read(deleteStudentUseCaseProvider)(id);
    } catch (e) {
      // Rollback on failure
      state = state.copyWith(
        students: previousStudents,
        total: previousTotal,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Student? findById(int id) {
    for (final student in state.students) {
      if (student.id == id) return student;
    }
    return null;
  }
}

final studentListProvider =
    NotifierProvider<StudentListNotifier, StudentListState>(
  StudentListNotifier.new,
);
