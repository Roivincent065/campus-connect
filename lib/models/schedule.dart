class ScheduleItem {
  final int id;
  final String subjectCode;
  final String subjectName;
  final String instructor;
  final String room;
  final String day;
  final String timeStart;
  final String timeEnd;
  final int units;
  final String section;
  final String type;

  const ScheduleItem({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.instructor,
    required this.room,
    required this.day,
    required this.timeStart,
    required this.timeEnd,
    required this.units,
    required this.section,
    required this.type,
  });

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: (json['id'] as num).toInt(),
      subjectCode: (json['subject_code'] ?? '') as String,
      subjectName: (json['subject_name'] ?? '') as String,
      instructor: (json['instructor'] ?? 'TBA') as String,
      room: (json['room'] ?? 'TBA') as String,
      day: (json['day'] ?? '') as String,
      timeStart: (json['time_start'] ?? '') as String,
      timeEnd: (json['time_end'] ?? '') as String,
      units: (json['units'] as num?)?.toInt() ?? 0,
      section: (json['section'] ?? '') as String,
      type: (json['type'] ?? 'Lecture') as String,
    );
  }
}

class DaySchedule {
  final String day;
  final List<ScheduleItem> classes;

  const DaySchedule({
    required this.day,
    required this.classes,
  });

  factory DaySchedule.fromJson(Map<String, dynamic> json) {
    final rawClasses = (json['classes'] as List<dynamic>?) ?? const [];
    return DaySchedule(
      day: (json['day'] ?? '') as String,
      classes: rawClasses
          .map((item) => ScheduleItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ScheduleData {
  final String studentName;
  final String? studentId;
  final List<DaySchedule> weeklySchedule;
  final int totalSubjects;
  final int totalUnits;
  final String schoolYear;
  final String semester;

  const ScheduleData({
    required this.studentName,
    this.studentId,
    required this.weeklySchedule,
    required this.totalSubjects,
    required this.totalUnits,
    required this.schoolYear,
    required this.semester,
  });

  factory ScheduleData.fromJson(Map<String, dynamic> json) {
    final student = json['student'] as Map<String, dynamic>? ?? const {};
    final summary = json['summary'] as Map<String, dynamic>? ?? const {};
    final weekly = (json['weekly_schedule'] as List<dynamic>?) ?? const [];

    return ScheduleData(
      studentName: (student['name'] ?? '') as String,
      studentId: student['student_id'] as String?,
      weeklySchedule: weekly
          .map((d) => DaySchedule.fromJson(d as Map<String, dynamic>))
          .toList(),
      totalSubjects: (summary['total_subjects'] as num?)?.toInt() ?? 0,
      totalUnits: (summary['total_units'] as num?)?.toInt() ?? 0,
      schoolYear: (summary['school_year'] ?? '') as String,
      semester: (summary['semester'] ?? '') as String,
    );
  }
}
