import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/mock_database_service.dart';

class AuthProvider extends ChangeNotifier {
  final MockDatabaseService _db = MockDatabaseService();

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  List<User> get allTeachers => _db.allTeachers;
  List<User> get allUsers => _db.allUsers;
  List<User> get allStaff => _db.allStaff;

  String generateNextTeacherId() => _db.generateNextTeacherId();
  String generateNextAdminStaffId() => _db.generateNextAdminStaffId();

  bool isEmailTaken(String email, {String? excludeUserId}) =>
      _db.isEmailTaken(email, excludeUserId: excludeUserId);

  AuthProvider() {
    // App starts on Login Screen with no user logged in initially
    _currentUser = null;
  }

  bool login(String email, String password) {
    final user = _db.login(email, password: password);
    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool registerTeacher({
    required String name,
    required String email,
    required String password,
    List<String> assignedClassIds = const [],
  }) {
    if (_db.isEmailTaken(email)) {
      return false;
    }

    final newUser = User(
      id: _db.generateNextTeacherId(),
      staffId: _db.generateNextTeacherStaffId(),
      name: name.trim(),
      email: email.trim(),
      password: password,
      role: UserRole.teacher,
      assignedClassIds: assignedClassIds,
    );

    _db.registerUser(newUser);
    _currentUser = newUser;
    notifyListeners();
    return true;
  }

  bool addStaffByAdmin({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) {
    if (_db.isEmailTaken(email)) {
      return false;
    }

    final newUser = User(
      id: role == UserRole.admin ? 'admin_${DateTime.now().millisecondsSinceEpoch}' : _db.generateNextTeacherId(),
      staffId: role == UserRole.admin ? _db.generateNextAdminStaffId() : _db.generateNextTeacherStaffId(),
      name: name.trim(),
      email: email.trim(),
      password: password,
      role: role,
    );

    _db.registerUser(newUser);
    notifyListeners();
    return true;
  }

  void updateStaffMember(User staff) {
    _db.updateUser(staff);
    if (_currentUser?.id == staff.id) {
      _currentUser = staff;
    }
    notifyListeners();
  }

  void deleteStaffMember(String staffId) {
    _db.deleteUser(staffId);
    if (_currentUser?.id == staffId) {
      _currentUser = null;
    }
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
