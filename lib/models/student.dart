class Student {
  final String id;
  final String rollNumber;
  final String name;
  final String classId;
  final String gender;
  final String parentContact;

  Student({
    required this.id,
    required this.rollNumber,
    required this.name,
    required this.classId,
    required this.gender,
    required this.parentContact,
  });

  Student copyWith({
    String? id,
    String? rollNumber,
    String? name,
    String? classId,
    String? gender,
    String? parentContact,
  }) {
    return Student(
      id: id ?? this.id,
      rollNumber: rollNumber ?? this.rollNumber,
      name: name ?? this.name,
      classId: classId ?? this.classId,
      gender: gender ?? this.gender,
      parentContact: parentContact ?? this.parentContact,
    );
  }
}
