import 'package:hive/hive.dart';

import '../../domain/entities/student.dart';

part 'student_model.g.dart';

@HiveType(typeId: 1)
class StudentModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String course;

  @HiveField(4)
  final int yearLevel;

  @HiveField(5)
  final String? studentNumber;

  @HiveField(6)
  final DateTime? createdAt;

  @HiveField(7)
  final DateTime? updatedAt;

  StudentModel({
    required this.id,
    required this.name,
    required this.email,
    required this.course,
    required this.yearLevel,
    this.studentNumber,
    this.createdAt,
    this.updatedAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      course: (json['course'] ?? '') as String,
      yearLevel: (json['year_level'] as num?)?.toInt() ?? 1,
      studentNumber: json['student_number'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'course': course,
      'year_level': yearLevel,
      'student_number': studentNumber,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Student toEntity() {
    return Student(
      id: id,
      name: name,
      email: email,
      course: course,
      yearLevel: yearLevel,
      studentNumber: studentNumber,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory StudentModel.fromEntity(Student student) {
    return StudentModel(
      id: student.id,
      name: student.name,
      email: student.email,
      course: student.course,
      yearLevel: student.yearLevel,
      studentNumber: student.studentNumber,
      createdAt: student.createdAt,
      updatedAt: student.updatedAt,
    );
  }
}
