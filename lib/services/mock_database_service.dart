import '../models/user_model.dart';
import '../models/school_class.dart';
import '../models/student.dart';
import '../models/attendance_record.dart';

class MockDatabaseService {
  static final MockDatabaseService _instance = MockDatabaseService._internal();
  factory MockDatabaseService() => _instance;
  MockDatabaseService._internal() {
    _initDemoData();
  }

  final List<User> _users = [];
  final List<SchoolClass> _classes = [];
  final List<Student> _students = [];
  final List<ClassAttendanceSession> _sessions = [];

  void _initDemoData() {
    // 1. Initial Users (with passwords & staff IDs)
    _users.addAll([
      User(
        id: 'teacher_1',
        staffId: 'TCH-101',
        name: 'Mr. David Miller',
        email: 'teacher@school.edu',
        password: 'password123',
        role: UserRole.teacher,
        assignedClassIds: ['class_101', 'class_102'],
      ),
      User(
        id: 'teacher_2',
        staffId: 'TCH-102',
        name: 'Ms. Sarah Jenkins',
        email: 'sarah@school.edu',
        password: 'password123',
        role: UserRole.teacher,
        assignedClassIds: ['class_103'],
      ),
      User(
        id: 'admin_1',
        staffId: 'ADM-001',
        name: 'Karist (School Management Admin)',
        email: 'karist@gmail.com',
        password: 'karist@2027',
        role: UserRole.admin,
      ),
    ]);

    // 2. Classes
    _classes.addAll([
      SchoolClass(
        id: 'class_101',
        name: 'Form 1A',
        subject: 'General Roll Call',
        teacherId: 'teacher_1',
        teacherName: 'Mr. David Miller',
        totalStudents: 8,
      ),
      SchoolClass(
        id: 'class_102',
        name: 'Form 2B',
        subject: 'General Roll Call',
        teacherId: 'teacher_1',
        teacherName: 'Mr. David Miller',
        totalStudents: 7,
      ),
      SchoolClass(
        id: 'class_103',
        name: 'Grade 10',
        subject: 'Mathematics',
        teacherId: 'teacher_2',
        teacherName: 'Ms. Sarah Jenkins',
        totalStudents: 6,
      ),
    ]);

    // 3. Students
    _students.addAll([
      // Form 1A
      Student(id: 's1', rollNumber: '101', name: 'Alexander Wright', classId: 'class_101', gender: 'Male', parentContact: '+1234567890'),
      Student(id: 's2', rollNumber: '102', name: 'Beatrice Vance', classId: 'class_101', gender: 'Female', parentContact: '+1234567891'),
      Student(id: 's3', rollNumber: '103', name: 'Charles Montgomery', classId: 'class_101', gender: 'Male', parentContact: '+1234567892'),
      Student(id: 's4', rollNumber: '104', name: 'Diana Prince', classId: 'class_101', gender: 'Female', parentContact: '+1234567893'),
      Student(id: 's5', rollNumber: '105', name: 'Ethan Hunt', classId: 'class_101', gender: 'Male', parentContact: '+1234567894'),
      Student(id: 's6', rollNumber: '106', name: 'Fiona Gallagher', classId: 'class_101', gender: 'Female', parentContact: '+1234567895'),
      Student(id: 's7', rollNumber: '107', name: 'George Clark', classId: 'class_101', gender: 'Male', parentContact: '+1234567896'),
      Student(id: 's8', rollNumber: '108', name: 'Hannah Abbott', classId: 'class_101', gender: 'Female', parentContact: '+1234567897'),

      // Form 2B
      Student(id: 's9', rollNumber: '201', name: 'Ian Malcolm', classId: 'class_102', gender: 'Male', parentContact: '+1234567898'),
      Student(id: 's10', rollNumber: '202', name: 'Julia Roberts', classId: 'class_102', gender: 'Female', parentContact: '+1234567899'),
      Student(id: 's11', rollNumber: '203', name: 'Kevin Bacon', classId: 'class_102', gender: 'Male', parentContact: '+1234567800'),
      Student(id: 's12', rollNumber: '204', name: 'Laura Croft', classId: 'class_102', gender: 'Female', parentContact: '+1234567801'),
      Student(id: 's13', rollNumber: '205', name: 'Michael Scott', classId: 'class_102', gender: 'Male', parentContact: '+1234567802'),
      Student(id: 's14', rollNumber: '206', name: 'Nina Simone', classId: 'class_102', gender: 'Female', parentContact: '+1234567803'),
      Student(id: 's15', rollNumber: '207', name: 'Oliver Twist', classId: 'class_102', gender: 'Male', parentContact: '+1234567804'),

      // Grade 10
      Student(id: 's16', rollNumber: '301', name: 'Peter Parker', classId: 'class_103', gender: 'Male', parentContact: '+1234567805'),
      Student(id: 's17', rollNumber: '302', name: 'Quinn Fabray', classId: 'class_103', gender: 'Female', parentContact: '+1234567806'),
      Student(id: 's18', rollNumber: '303', name: 'Rachel Green', classId: 'class_103', gender: 'Female', parentContact: '+1234567807'),
      Student(id: 's19', rollNumber: '304', name: 'Steve Rogers', classId: 'class_103', gender: 'Male', parentContact: '+1234567808'),
      Student(id: 's20', rollNumber: '305', name: 'Tony Stark', classId: 'class_103', gender: 'Male', parentContact: '+1234567809'),
      Student(id: 's21', rollNumber: '306', name: 'Ursula Buffay', classId: 'class_103', gender: 'Female', parentContact: '+1234567810'),
    ]);

    // 4. Initial Attendance Sessions (Today & Yesterday)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    // Form 1A today attendance session (Submitted)
    _sessions.add(
      ClassAttendanceSession(
        id: 'session_1',
        classId: 'class_101',
        className: 'Form 1A',
        teacherId: 'teacher_1',
        teacherName: 'Mr. David Miller',
        date: today,
        timestamp: today.add(const Duration(hours: 8, minutes: 15)),
        isSubmitted: true,
        studentRecords: [
          StudentAttendance(studentId: 's1', studentName: 'Alexander Wright', rollNumber: '101', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's2', studentName: 'Beatrice Vance', rollNumber: '102', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's3', studentName: 'Charles Montgomery', rollNumber: '103', status: AttendanceStatus.absent, remark: 'Flu / Sick leave'),
          StudentAttendance(studentId: 's4', studentName: 'Diana Prince', rollNumber: '104', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's5', studentName: 'Ethan Hunt', rollNumber: '105', status: AttendanceStatus.late, remark: 'School bus delay (15 mins)'),
          StudentAttendance(studentId: 's6', studentName: 'Fiona Gallagher', rollNumber: '106', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's7', studentName: 'George Clark', rollNumber: '107', status: AttendanceStatus.excused, remark: 'Sports competition'),
          StudentAttendance(studentId: 's8', studentName: 'Hannah Abbott', rollNumber: '108', status: AttendanceStatus.present),
        ],
      ),
    );

    // Form 2B yesterday attendance session
    _sessions.add(
      ClassAttendanceSession(
        id: 'session_2',
        classId: 'class_102',
        className: 'Form 2B',
        teacherId: 'teacher_1',
        teacherName: 'Mr. David Miller',
        date: yesterday,
        timestamp: yesterday.add(const Duration(hours: 8, minutes: 30)),
        isSubmitted: true,
        studentRecords: [
          StudentAttendance(studentId: 's9', studentName: 'Ian Malcolm', rollNumber: '201', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's10', studentName: 'Julia Roberts', rollNumber: '202', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's11', studentName: 'Kevin Bacon', rollNumber: '203', status: AttendanceStatus.absent, remark: 'Family event'),
          StudentAttendance(studentId: 's12', studentName: 'Laura Croft', rollNumber: '204', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's13', studentName: 'Michael Scott', rollNumber: '205', status: AttendanceStatus.late, remark: 'Late arrival'),
          StudentAttendance(studentId: 's14', studentName: 'Nina Simone', rollNumber: '206', status: AttendanceStatus.present),
          StudentAttendance(studentId: 's15', studentName: 'Oliver Twist', rollNumber: '207', status: AttendanceStatus.present),
        ],
      ),
    );
  }

  // AUTO GENERATION & UNIQUE ID GENERATORS
  String generateNextRollNumber() {
    int maxRoll = 100;
    for (var s in _students) {
      final parsed = int.tryParse(s.rollNumber);
      if (parsed != null && parsed > maxRoll) {
        maxRoll = parsed;
      }
    }
    return '${maxRoll + 1}';
  }

  String generateNextTeacherStaffId() {
    int maxId = 100;
    for (var u in _users) {
      if (u.staffId.startsWith('TCH-')) {
        final parsed = int.tryParse(u.staffId.replaceAll('TCH-', ''));
        if (parsed != null && parsed > maxId) {
          maxId = parsed;
        }
      }
    }
    return 'TCH-${maxId + 1}';
  }

  String generateNextAdminStaffId() {
    int maxId = 0;
    for (var u in _users) {
      if (u.staffId.startsWith('ADM-')) {
        final parsed = int.tryParse(u.staffId.replaceAll('ADM-', ''));
        if (parsed != null && parsed > maxId) {
          maxId = parsed;
        }
      }
    }
    return 'ADM-${(maxId + 1).toString().padLeft(3, '0')}';
  }

  String generateNextStudentId() {
    return 's_${DateTime.now().millisecondsSinceEpoch}';
  }

  String generateNextTeacherId() {
    return 'tch_${DateTime.now().millisecondsSinceEpoch}';
  }

  String generateNextClassId() {
    return 'cls_${DateTime.now().millisecondsSinceEpoch}';
  }

  bool isRollNumberTaken(String rollNumber, {String? excludeStudentId}) {
    return _students.any((s) => s.rollNumber.trim() == rollNumber.trim() && s.id != excludeStudentId);
  }

  bool isEmailTaken(String email, {String? excludeUserId}) {
    return _users.any((u) => u.email.trim().toLowerCase() == email.trim().toLowerCase() && u.id != excludeUserId);
  }

  // STUDENT ATTENDANCE STATS SUMMARY
  Map<String, dynamic> getStudentAttendanceSummary(String studentId) {
    int totalSessions = 0;
    int present = 0;
    int absent = 0;
    int late = 0;
    int excused = 0;

    for (var session in _sessions) {
      for (var record in session.studentRecords) {
        if (record.studentId == studentId) {
          totalSessions++;
          if (record.status == AttendanceStatus.present) present++;
          if (record.status == AttendanceStatus.absent) absent++;
          if (record.status == AttendanceStatus.late) late++;
          if (record.status == AttendanceStatus.excused) excused++;
        }
      }
    }

    double percentage = totalSessions == 0 ? 100.0 : ((present + excused) / totalSessions) * 100;

    return {
      'totalSessions': totalSessions,
      'present': present,
      'absent': absent,
      'late': late,
      'excused': excused,
      'percentage': percentage,
    };
  }

  // User Auth queries
  User? login(String email, {String? password}) {
    try {
      final user = _users.firstWhere((u) => u.email.toLowerCase() == email.trim().toLowerCase());
      if (password != null && password.isNotEmpty) {
        if (user.password == password) return user;
        return null;
      }
      return user;
    } catch (_) {
      return null;
    }
  }

  List<User> get allUsers => List.unmodifiable(_users);
  List<User> get allTeachers => _users.where((u) => u.role == UserRole.teacher).toList();
  List<User> get allStaff => List.unmodifiable(_users);

  void registerUser(User user) {
    _users.add(user);
  }

  void updateUser(User user) {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      _users[index] = user;
    }
  }

  void deleteUser(String userId) {
    _users.removeWhere((u) => u.id == userId);
  }

  // Class queries & CRUD
  List<SchoolClass> get allClasses => List.unmodifiable(_classes);

  List<SchoolClass> getClassesForTeacher(String teacherId) {
    return _classes.where((c) => c.teacherId == teacherId).toList();
  }

  SchoolClass? getClassById(String classId) {
    try {
      return _classes.firstWhere((c) => c.id == classId);
    } catch (_) {
      return null;
    }
  }

  void addClass(SchoolClass schoolClass) {
    _classes.add(schoolClass);
  }

  void updateClass(SchoolClass schoolClass) {
    final index = _classes.indexWhere((c) => c.id == schoolClass.id);
    if (index >= 0) {
      _classes[index] = schoolClass;
    }
  }

  void deleteClass(String classId) {
    _classes.removeWhere((c) => c.id == classId);
  }

  // Student queries & CRUD
  List<Student> getStudentsForClass(String classId) {
    return _students.where((s) => s.classId == classId).toList();
  }

  List<Student> get allStudents => List.unmodifiable(_students);

  void addStudent(Student student) {
    _students.add(student);

    // Update class student count
    final schoolClass = getClassById(student.classId);
    if (schoolClass != null) {
      final updatedClass = schoolClass.copyWith(totalStudents: schoolClass.totalStudents + 1);
      updateClass(updatedClass);
    }
  }

  void updateStudent(Student student) {
    final index = _students.indexWhere((s) => s.id == student.id);
    if (index >= 0) {
      _students[index] = student;
    }
  }

  void deleteStudent(String studentId) {
    final student = _students.firstWhere((s) => s.id == studentId, orElse: () => Student(id: '', rollNumber: '', name: '', classId: '', gender: '', parentContact: ''));
    if (student.id.isNotEmpty) {
      final schoolClass = getClassById(student.classId);
      if (schoolClass != null && schoolClass.totalStudents > 0) {
        final updatedClass = schoolClass.copyWith(totalStudents: schoolClass.totalStudents - 1);
        updateClass(updatedClass);
      }
    }
    _students.removeWhere((s) => s.id == studentId);
  }

  // Attendance Queries
  List<ClassAttendanceSession> get allSessions => List.unmodifiable(_sessions);

  ClassAttendanceSession? getSessionForClassAndDate(String classId, DateTime date) {
    final targetDate = DateTime(date.year, date.month, date.day);
    try {
      return _sessions.firstWhere((s) {
        final sDate = DateTime(s.date.year, s.date.month, s.date.day);
        return s.classId == classId && sDate == targetDate;
      });
    } catch (_) {
      return null;
    }
  }

  void saveAttendanceSession(ClassAttendanceSession session) {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index >= 0) {
      _sessions[index] = session;
    } else {
      _sessions.add(session);
    }
  }
}
