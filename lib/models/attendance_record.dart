enum AttendanceStatus { present, absent, late, excused }

extension AttendanceStatusExtension on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.excused:
        return 'Excused';
    }
  }
}

class StudentAttendance {
  final String studentId;
  final String studentName;
  final String rollNumber;
  AttendanceStatus status;
  String remark;

  StudentAttendance({
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    this.status = AttendanceStatus.present,
    this.remark = '',
  });

  StudentAttendance copyWith({
    AttendanceStatus? status,
    String? remark,
  }) {
    return StudentAttendance(
      studentId: studentId,
      studentName: studentName,
      rollNumber: rollNumber,
      status: status ?? this.status,
      remark: remark ?? this.remark,
    );
  }
}

class ClassAttendanceSession {
  final String id;
  final String classId;
  final String className;
  final String teacherId;
  final String teacherName;
  final DateTime date;
  final DateTime timestamp;
  final List<StudentAttendance> studentRecords;
  final bool isSubmitted;

  ClassAttendanceSession({
    required this.id,
    required this.classId,
    required this.className,
    required this.teacherId,
    required this.teacherName,
    required this.date,
    required this.timestamp,
    required this.studentRecords,
    this.isSubmitted = true,
  });

  int get total => studentRecords.length;
  int get presentCount =>
      studentRecords.where((r) => r.status == AttendanceStatus.present).length;
  int get absentCount =>
      studentRecords.where((r) => r.status == AttendanceStatus.absent).length;
  int get lateCount =>
      studentRecords.where((r) => r.status == AttendanceStatus.late).length;
  int get excusedCount =>
      studentRecords.where((r) => r.status == AttendanceStatus.excused).length;

  double get attendancePercentage =>
      total == 0 ? 0.0 : ((presentCount + excusedCount) / total) * 100;
}
