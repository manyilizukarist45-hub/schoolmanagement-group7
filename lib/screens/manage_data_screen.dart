import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';
import '../models/school_class.dart';
import '../models/student.dart';
import '../models/user_model.dart';

class ManageDataScreen extends StatefulWidget {
  const ManageDataScreen({super.key});

  @override
  State<ManageDataScreen> createState() => _ManageDataScreenState();
}

class _ManageDataScreenState extends State<ManageDataScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _studentSearchQuery = '';
  String _classSearchQuery = '';
  String _staffSearchQuery = '';

  // Track revealed staff passwords
  final Set<String> _revealedPasswordStaffIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ==================== STUDENT DIALOGS ====================

  void _showStudentDialog(BuildContext context, {Student? studentToEdit}) {
    final attendanceProv = Provider.of<AttendanceProvider>(context, listen: false);

    final autoRollNumber = studentToEdit?.rollNumber ?? attendanceProv.generateNextRollNumber();

    final nameCtrl = TextEditingController(text: studentToEdit?.name ?? '');
    final rollCtrl = TextEditingController(text: autoRollNumber);
    final parentCtrl = TextEditingController(text: studentToEdit?.parentContact ?? '+1234567800');

    String selectedClass = studentToEdit?.classId ??
        (attendanceProv.allClasses.isNotEmpty ? attendanceProv.allClasses.first.id : '');
    String selectedGender = studentToEdit?.gender ?? 'Male';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(studentToEdit == null ? 'Add New Student' : 'Edit Student Information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Student Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: rollCtrl,
                decoration: const InputDecoration(
                  labelText: 'Roll Number / Student ID (Auto-Provided)',
                  helperText: 'Unique roll number for roll call',
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedClass.isNotEmpty ? selectedClass : null,
                decoration: const InputDecoration(labelText: 'Assigned Class'),
                items: attendanceProv.allClasses.map((c) {
                  return DropdownMenuItem(value: c.id, child: Text(c.name));
                }).toList(),
                onChanged: (val) {
                  if (val != null) selectedClass = val;
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: const [
                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                ],
                onChanged: (val) {
                  if (val != null) selectedGender = val;
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: parentCtrl,
                decoration: const InputDecoration(labelText: 'Parent Phone Contact'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final roll = rollCtrl.text.trim();
              if (nameCtrl.text.trim().isEmpty || roll.isEmpty) {
                return;
              }

              if (attendanceProv.isRollNumberTaken(roll, excludeStudentId: studentToEdit?.id)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Roll Number "$roll" is already assigned to another student!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              if (studentToEdit == null) {
                attendanceProv.addStudent(
                  name: nameCtrl.text.trim(),
                  rollNumber: roll,
                  classId: selectedClass,
                  gender: selectedGender,
                  parentContact: parentCtrl.text.trim(),
                );
              } else {
                attendanceProv.updateStudent(
                  studentToEdit.copyWith(
                    name: nameCtrl.text.trim(),
                    rollNumber: roll,
                    classId: selectedClass,
                    gender: selectedGender,
                    parentContact: parentCtrl.text.trim(),
                  ),
                );
              }
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(studentToEdit == null ? 'Student registered with ID $roll!' : 'Student updated!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(studentToEdit == null ? 'Add Student' : 'Save Changes'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteStudent(BuildContext context, Student student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to remove ${student.name} (${student.rollNumber})?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Provider.of<AttendanceProvider>(context, listen: false).deleteStudent(student.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Student deleted'), backgroundColor: Colors.red),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ==================== CLASS DIALOGS ====================

  void _showClassDialog(BuildContext context, {SchoolClass? classToEdit}) {
    final attendanceProv = Provider.of<AttendanceProvider>(context, listen: false);
    final authProv = Provider.of<AuthProvider>(context, listen: false);

    final nameCtrl = TextEditingController(text: classToEdit?.name ?? '');
    final subjectCtrl = TextEditingController(text: classToEdit?.subject ?? 'General Roll Call');

    final teachers = authProv.allTeachers;
    String selectedTeacherId = classToEdit?.teacherId ?? (teachers.isNotEmpty ? teachers.first.id : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(classToEdit == null ? 'Add New Class' : 'Edit Class Information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Class Name',
                  hintText: 'e.g. Form 3C, Grade 11',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(
                  labelText: 'Subject / Session',
                  hintText: 'e.g. Mathematics, General Roll Call',
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedTeacherId.isNotEmpty ? selectedTeacherId : null,
                decoration: const InputDecoration(labelText: 'Assigned Teacher'),
                items: teachers.map((t) {
                  return DropdownMenuItem(value: t.id, child: Text('${t.name} (${t.staffId})'));
                }).toList(),
                onChanged: (val) {
                  if (val != null) selectedTeacherId = val;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                final teacher = teachers.firstWhere(
                  (t) => t.id == selectedTeacherId,
                  orElse: () => User(id: '', staffId: 'TCH-000', name: 'Unassigned', email: '', password: '', role: UserRole.teacher),
                );

                if (classToEdit == null) {
                  attendanceProv.addClass(
                    name: nameCtrl.text.trim(),
                    subject: subjectCtrl.text.trim(),
                    teacherId: teacher.id,
                    teacherName: teacher.name,
                  );
                } else {
                  attendanceProv.updateClass(
                    classToEdit.copyWith(
                      name: nameCtrl.text.trim(),
                      subject: subjectCtrl.text.trim(),
                      teacherId: teacher.id,
                      teacherName: teacher.name,
                    ),
                  );
                }
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(classToEdit == null ? 'Class created successfully!' : 'Class details updated!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: Text(classToEdit == null ? 'Add Class' : 'Save Changes'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteClass(BuildContext context, SchoolClass schoolClass) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text('Are you sure you want to delete ${schoolClass.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Provider.of<AttendanceProvider>(context, listen: false).deleteClass(schoolClass.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Class deleted'), backgroundColor: Colors.red),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ==================== STAFF / ADMIN DIALOGS ====================

  void _showStaffDialog(BuildContext context, {User? staffToEdit}) {
    final authProv = Provider.of<AuthProvider>(context, listen: false);

    final nameCtrl = TextEditingController(text: staffToEdit?.name ?? '');
    final emailCtrl = TextEditingController(text: staffToEdit?.email ?? '');
    final passwordCtrl = TextEditingController(text: staffToEdit?.password ?? 'password123');
    UserRole selectedRole = staffToEdit?.role ?? UserRole.teacher;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(staffToEdit == null ? 'Register New Staff Member' : 'Edit Staff Credentials'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: passwordCtrl,
                  decoration: const InputDecoration(labelText: 'Account Password'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  value: selectedRole,
                  decoration: const InputDecoration(labelText: 'System Access Role'),
                  items: const [
                    DropdownMenuItem(value: UserRole.teacher, child: Text('Teacher')),
                    DropdownMenuItem(value: UserRole.admin, child: Text('Administrator (Admin)')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setStateDialog(() {
                        selectedRole = val;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final email = emailCtrl.text.trim();
                final name = nameCtrl.text.trim();
                final password = passwordCtrl.text.trim();

                if (name.isEmpty || email.isEmpty || password.isEmpty) return;

                if (authProv.isEmailTaken(email, excludeUserId: staffToEdit?.id)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Email "$email" is already registered to another user!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                if (staffToEdit == null) {
                  authProv.addStaffByAdmin(
                    name: name,
                    email: email,
                    password: password,
                    role: selectedRole,
                  );
                } else {
                  authProv.updateStaffMember(
                    staffToEdit.copyWith(
                      name: name,
                      email: email,
                      password: password,
                      role: selectedRole,
                    ),
                  );
                }
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(staffToEdit == null ? 'Staff member registered successfully!' : 'Staff credentials updated!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: Text(staffToEdit == null ? 'Register Staff' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteStaff(BuildContext context, User staff) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Staff Account'),
        content: Text('Are you sure you want to remove staff member ${staff.name} (${staff.staffId})?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).deleteStaffMember(staff.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Staff account removed'), backgroundColor: Colors.red),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProv = Provider.of<AttendanceProvider>(context);
    final authProv = Provider.of<AuthProvider>(context);
    final currentUser = authProv.currentUser;

    // SECURITY GUARD: Teachers cannot access Admin directory
    if (currentUser == null || !currentUser.isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Access Denied'),
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
        ),
        drawer: const AppDrawer(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.security_rounded, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Admin Authorization Required',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your account is logged in as a Teacher. Only School Administrators can manage classes, teachers, and student rosters.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Return to Portal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Filters
    final filteredStudents = attendanceProv.allStudents.where((s) {
      final q = _studentSearchQuery.toLowerCase();
      return s.name.toLowerCase().contains(q) || s.rollNumber.toLowerCase().contains(q);
    }).toList();

    final filteredClasses = attendanceProv.allClasses.where((c) {
      final q = _classSearchQuery.toLowerCase();
      return c.name.toLowerCase().contains(q) || c.subject.toLowerCase().contains(q);
    }).toList();

    final filteredStaff = authProv.allStaff.where((t) {
      final q = _staffSearchQuery.toLowerCase();
      return t.name.toLowerCase().contains(q) || t.email.toLowerCase().contains(q) || t.staffId.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('School Management Directory'),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.amberAccent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.school_outlined), text: 'Students'),
            Tab(icon: Icon(Icons.class_outlined), text: 'Classes'),
            Tab(icon: Icon(Icons.badge_outlined), text: 'Staff & Admins'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ==================== 1. STUDENTS TAB ====================
          Scaffold(
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: TextField(
                    onChanged: (val) => setState(() => _studentSearchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search student by name or roll no...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final s = filteredStudents[index];
                      final schoolClass = attendanceProv.allClasses.firstWhere(
                        (c) => c.id == s.classId,
                        orElse: () => attendanceProv.allClasses.isNotEmpty
                            ? attendanceProv.allClasses.first
                            : SchoolClass(id: '', name: 'N/A', subject: '', teacherId: '', teacherName: '', totalStudents: 0),
                      );

                      final summary = attendanceProv.getStudentAttendanceSummary(s.id);
                      final pct = summary['percentage'] as double;
                      final isLowAttendance = pct < 75.0;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isLowAttendance ? Colors.red.shade100 : Colors.blue.shade100,
                            child: Text(
                              s.rollNumber,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isLowAttendance ? Colors.red.shade900 : Colors.blue.shade900,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isLowAttendance ? Colors.red.shade50 : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isLowAttendance ? Colors.red.shade200 : Colors.green.shade200,
                                  ),
                                ),
                                child: Text(
                                  '${pct.toStringAsFixed(0)}% Rate',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isLowAttendance ? Colors.red.shade900 : Colors.green.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text('Class: ${schoolClass.name} • Contact: ${s.parentContact}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                onPressed: () => _showStudentDialog(context, studentToEdit: s),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _confirmDeleteStudent(context, s),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showStudentDialog(context),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Add Student'),
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
            ),
          ),

          // ==================== 2. CLASSES TAB ====================
          Scaffold(
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: TextField(
                    onChanged: (val) => setState(() => _classSearchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search class by name or subject...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: filteredClasses.length,
                    itemBuilder: (context, index) {
                      final c = filteredClasses[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(Icons.class_, color: Color(0xFF0F172A), size: 32),
                          title: Row(
                            children: [
                              Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(width: 8),
                              Chip(
                                label: Text(c.id),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: Colors.blue.shade50,
                              ),
                            ],
                          ),
                          subtitle: Text('Subject: ${c.subject}\nTeacher: ${c.teacherName}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                onPressed: () => _showClassDialog(context, classToEdit: c),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _confirmDeleteClass(context, c),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showClassDialog(context),
              icon: const Icon(Icons.add_business_outlined),
              label: const Text('Add New Class'),
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
            ),
          ),

          // ==================== 3. STAFF & ADMINS TAB ====================
          Scaffold(
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: TextField(
                    onChanged: (val) => setState(() => _staffSearchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search staff by name, email or staff ID...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: filteredStaff.length,
                    itemBuilder: (context, index) {
                      final staff = filteredStaff[index];
                      final isPasswordRevealed = _revealedPasswordStaffIds.contains(staff.id);
                      final isStaffAdmin = staff.isAdmin;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isStaffAdmin ? Colors.amber.shade100 : Colors.indigo.shade100,
                            child: Text(
                              staff.name.isNotEmpty ? staff.name[0] : 'S',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isStaffAdmin ? Colors.amber.shade900 : Colors.indigo.shade900,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(staff.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isStaffAdmin ? Colors.amber.shade700 : Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${staff.staffId} • ${isStaffAdmin ? 'ADMIN' : 'TEACHER'}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isStaffAdmin ? Colors.white : Colors.blue.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Email: ${staff.email}'),
                              Row(
                                children: [
                                  Text(
                                    'Password: ${isPasswordRevealed ? staff.password : '••••••••'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isPasswordRevealed ? Colors.indigo : Colors.grey.shade700,
                                      fontWeight: isPasswordRevealed ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (isPasswordRevealed) {
                                          _revealedPasswordStaffIds.remove(staff.id);
                                        } else {
                                          _revealedPasswordStaffIds.add(staff.id);
                                        }
                                      });
                                    },
                                    child: Icon(
                                      isPasswordRevealed ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      size: 16,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                onPressed: () => _showStaffDialog(context, staffToEdit: staff),
                              ),
                              if (staff.id != currentUser.id)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _confirmDeleteStaff(context, staff),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showStaffDialog(context),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Add Staff / Admin'),
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
