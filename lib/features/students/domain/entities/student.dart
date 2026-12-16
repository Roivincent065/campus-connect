class Student {
  final int id;
  final String name;
  final String email;
  final String course;
  final int yearLevel;
  final String? studentNumber;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Student({
    required this.id,
    required this.name,
    required this.email,
    required this.course,
    required this.yearLevel,
    this.studentNumber,
    this.createdAt,
    this.updatedAt,
  });

  Student copyWith({
    int? id,
    String? name,
    String? email,
    String? course,
    int? yearLevel,
    String? studentNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      course: course ?? this.course,
      yearLevel: yearLevel ?? this.yearLevel,
      studentNumber: studentNumber ?? this.studentNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Student &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.course == course &&
        other.yearLevel == yearLevel &&
        other.studentNumber == studentNumber;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, email, course, yearLevel, studentNumber);
}

class PaginatedStudents {
  final List<Student> students;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isFromCache;

  const PaginatedStudents({
    required this.students,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.isFromCache = false,
  });

  bool get hasMore => !isFromCache && currentPage < lastPage;
}
