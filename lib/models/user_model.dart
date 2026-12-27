enum UserRole { admin, teacher }

class User {
  final String id;
  final String staffId; // Auto-provided Staff / Account ID (e.g. TCH-101)
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final List<String> assignedClassIds;

  User({
    required this.id,
    this.staffId = '',
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.assignedClassIds = const [],
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isTeacher => role == UserRole.teacher;

  User copyWith({
    String? id,
    String? staffId,
    String? name,
    String? email,
    String? password,
    UserRole? role,
    List<String>? assignedClassIds,
  }) {
    return User(
      id: id ?? this.id,
      staffId: staffId ?? this.staffId,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      assignedClassIds: assignedClassIds ?? this.assignedClassIds,
    );
  }
}
