class SchoolClass {
  final String id;
  final String name; // e.g., "Form 1A", "Form 2B", "Grade 10"
  final String subject; // e.g., "General Roll Call", "Mathematics"
  final String teacherId;
  final String teacherName;
  final int totalStudents;

  SchoolClass({
    required this.id,
    required this.name,
    required this.subject,
    required this.teacherId,
    required this.teacherName,
    required this.totalStudents,
  });

  SchoolClass copyWith({
    String? id,
    String? name,
    String? subject,
    String? teacherId,
    String? teacherName,
    int? totalStudents,
  }) {
    return SchoolClass(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      totalStudents: totalStudents ?? this.totalStudents,
    );
  }
}
