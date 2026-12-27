import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/school_class.dart';
import '../models/student.dart';
import '../models/attendance_record.dart';
import '../services/mock_database_service.dart';

class AttendanceProvider extends ChangeNotifier {
  final MockDatabaseService _db = MockDatabaseService();

  // Active state for Roll Call
  SchoolClass? _activeClass;
  DateTime _selectedDate = DateTime.now();
  List<StudentAttendance> _activeRecords = [];
  String _activeSessionId = '';
  bool _isAlreadySubmitted = false;

  SchoolClass? get activeClass => _activeClass;
  DateTime get selectedDate => _selectedDate;
  List<StudentAttendance> get activeRecords => _activeRecords;
  bool get isAlreadySubmitted => _isAlreadySubmitted;

  // Real-time getters
  List<SchoolClass> get allClasses => _db.allClasses;
  List<Student> get allStudents => _db.allStudents;
  List<ClassAttendanceSession> get allSessions => _db.allSessions;

  // AUTO GENERATORS
  String generateNextRollNumber() => _db.generateNextRollNumber();
  String generateNextClassId() => _db.generateNextClassId();
  bool isRollNumberTaken(String rollNumber, {String? excludeStudentId}) =>
      _db.isRollNumberTaken(rollNumber, excludeStudentId: excludeStudentId);

  Map<String, dynamic> getStudentAttendanceSummary(String studentId) =>
      _db.getStudentAttendanceSummary(studentId);

  List<SchoolClass> getTeacherClasses(String teacherId) {
    return _db.getClassesForTeacher(teacherId);
  }

  ClassAttendanceSession? getSessionForClassAndDate(String classId, DateTime date) {
    return _db.getSessionForClassAndDate(classId, date);
  }

  // Set up attendance screen for selected class & date
  void selectClassAndDate(SchoolClass schoolClass, DateTime date) {
    _activeClass = schoolClass;
    _selectedDate = DateTime(date.year, date.month, date.day);

    final existingSession = _db.getSessionForClassAndDate(schoolClass.id, _selectedDate);

    if (existingSession != null) {
      _activeSessionId = existingSession.id;
      _isAlreadySubmitted = existingSession.isSubmitted;
      _activeRecords = existingSession.studentRecords
          .map((r) => r.copyWith())
          .toList();
    } else {
      _activeSessionId = 'sess_${DateTime.now().millisecondsSinceEpoch}';
      _isAlreadySubmitted = false;
      final students = _db.getStudentsForClass(schoolClass.id);
      _activeRecords = students
          .map(
            (s) => StudentAttendance(
              studentId: s.id,
              studentName: s.name,
              rollNumber: s.rollNumber,
              status: AttendanceStatus.present,
              remark: '',
            ),
          )
          .toList();
    }

    notifyListeners();
  }

  void updateStudentStatus(String studentId, AttendanceStatus newStatus) {
    final index = _activeRecords.indexWhere((r) => r.studentId == studentId);
    if (index >= 0) {
      _activeRecords[index].status = newStatus;
      notifyListeners();
    }
  }

  void updateStudentRemark(String studentId, String remark) {
    final index = _activeRecords.indexWhere((r) => r.studentId == studentId);
    if (index >= 0) {
      _activeRecords[index].remark = remark;
      notifyListeners();
    }
  }

  void markAllPresent() {
    for (var record in _activeRecords) {
      record.status = AttendanceStatus.present;
    }
    notifyListeners();
  }

  bool saveActiveAttendance(User teacher) {
    if (_activeClass == null) return false;

    final session = ClassAttendanceSession(
      id: _activeSessionId,
      classId: _activeClass!.id,
      className: _activeClass!.name,
      teacherId: teacher.id,
      teacherName: teacher.name,
      date: _selectedDate,
      timestamp: DateTime.now(),
      studentRecords: List.from(_activeRecords),
      isSubmitted: true,
    );

    _db.saveAttendanceSession(session);
    _isAlreadySubmitted = true;
    notifyListeners();
    return true;
  }

  // Today stats calculation for Admin Dashboard
  Map<String, dynamic> getTodayStats() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todaySessions = _db.allSessions.where((s) {
      final sDate = DateTime(s.date.year, s.date.month, s.date.day);
      return sDate == today && s.isSubmitted;
    }).toList();

    int totalStudents = _db.allStudents.length;
    int presentToday = 0;
    int absentToday = 0;
    int lateToday = 0;
    int excusedToday = 0;

    for (var session in todaySessions) {
      presentToday += session.presentCount;
      absentToday += session.absentCount;
      lateToday += session.lateCount;
      excusedToday += session.excusedCount;
    }

    int markedStudents = presentToday + absentToday + lateToday + excusedToday;
    double percentage = markedStudents == 0
        ? 0.0
        : ((presentToday + excusedToday) / markedStudents) * 100;

    return {
      'totalStudents': totalStudents,
      'markedStudents': markedStudents,
      'presentToday': presentToday,
      'absentToday': absentToday,
      'lateToday': lateToday,
      'excusedToday': excusedToday,
      'percentage': percentage,
      'submittedSessionsCount': todaySessions.length,
      'totalClassesCount': _db.allClasses.length,
    };
  }

  // Get recent submissions timeline feed
  List<ClassAttendanceSession> getRecentSubmissions() {
    final sessions = List<ClassAttendanceSession>.from(_db.allSessions);
    sessions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sessions;
  }

  // Reports Filter Logic
  List<ClassAttendanceSession> getFilteredSessions({
    required String timeFrame, // 'daily', 'weekly', 'monthly'
    String? classId,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _db.allSessions.where((s) {
      final sDate = DateTime(s.date.year, s.date.month, s.date.day);

      // Class Filter
      if (classId != null && classId != 'all' && s.classId != classId) {
        return false;
      }

      // Time Filter
      if (timeFrame == 'daily') {
        return sDate == today;
      } else if (timeFrame == 'weekly') {
        final weekAgo = today.subtract(const Duration(days: 7));
        return sDate.isAfter(weekAgo) || sDate == today;
      } else if (timeFrame == 'monthly') {
        final monthAgo = today.subtract(const Duration(days: 30));
        return sDate.isAfter(monthAgo) || sDate == today;
      }
      return true;
    }).toList();
  }

  // Student CRUD
  void addStudent({
    required String name,
    required String rollNumber,
    required String classId,
    required String gender,
    required String parentContact,
  }) {
    final newStudent = Student(
      id: _db.generateNextStudentId(),
      rollNumber: rollNumber,
      name: name,
      classId: classId,
      gender: gender,
      parentContact: parentContact,
    );
    _db.addStudent(newStudent);
    notifyListeners();
  }

  void updateStudent(Student student) {
    _db.updateStudent(student);
    notifyListeners();
  }

  void deleteStudent(String studentId) {
    _db.deleteStudent(studentId);
    notifyListeners();
  }

  // Class CRUD
  void addClass({
    required String name,
    required String subject,
    required String teacherId,
    required String teacherName,
  }) {
    final newClass = SchoolClass(
      id: _db.generateNextClassId(),
      name: name,
      subject: subject,
      teacherId: teacherId,
      teacherName: teacherName,
      totalStudents: 0,
    );
    _db.addClass(newClass);
    notifyListeners();
  }

  void updateClass(SchoolClass schoolClass) {
    _db.updateClass(schoolClass);
    notifyListeners();
  }

  void deleteClass(String classId) {
    _db.deleteClass(classId);
    notifyListeners();
  }
}
