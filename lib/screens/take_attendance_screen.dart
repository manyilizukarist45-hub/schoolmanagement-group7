import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import '../models/attendance_record.dart';

class TakeAttendanceScreen extends StatefulWidget {
  const TakeAttendanceScreen({super.key});

  @override
  State<TakeAttendanceScreen> createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends State<TakeAttendanceScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showRemarkDialog(BuildContext context, StudentAttendance record) {
    final remarkController = TextEditingController(text: record.remark);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Remark for ${record.studentName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Roll No: ${record.rollNumber} • Status: ${record.status.label}',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: remarkController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'e.g. Sick leave note provided, Doctor appointment, Bus delay...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<AttendanceProvider>(context, listen: false)
                  .updateStudentRemark(record.studentId, remarkController.text.trim());
              Navigator.of(ctx).pop();
            },
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }

  void _notifyParent(BuildContext context, StudentAttendance record) {
    final attendanceProv = Provider.of<AttendanceProvider>(context, listen: false);
    final student = attendanceProv.allStudents.firstWhere(
      (s) => s.id == record.studentId,
      orElse: () => attendanceProv.allStudents.first,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              record.status == AttendanceStatus.absent ? Icons.warning_amber_rounded : Icons.access_time_rounded,
              color: record.status == AttendanceStatus.absent ? Colors.red : Colors.amber.shade900,
            ),
            const SizedBox(width: 8),
            const Text('Notify Parent/Guardian'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Student: ${record.studentName} (Roll No: ${record.rollNumber})'),
            Text('Status Today: ${record.status.label}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Parent Phone: ${student.parentContact}'),
            const Divider(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Automated Message:\n"Dear Parent/Guardian, this is to inform you that your child ${record.studentName} was marked ${record.status.label.toUpperCase()} for roll call today (${DateFormat('yyyy-MM-dd').format(DateTime.now())})."',
                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Simulated Direct Call to ${student.parentContact}...'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            icon: const Icon(Icons.phone),
            label: const Text('Call Parent'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Automated SMS notification sent to ${student.parentContact}!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            icon: const Icon(Icons.send_rounded),
            label: const Text('Send SMS Alert'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E293B),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showSubmitConfirmation(BuildContext context) {
    final attendanceProv = Provider.of<AttendanceProvider>(context, listen: false);
    final records = attendanceProv.activeRecords;
    final presentCount = records.where((r) => r.status == AttendanceStatus.present).length;
    final absentCount = records.where((r) => r.status == AttendanceStatus.absent).length;
    final lateCount = records.where((r) => r.status == AttendanceStatus.late).length;
    final excusedCount = records.where((r) => r.status == AttendanceStatus.excused).length;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Attendance Submission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Class: ${attendanceProv.activeClass?.name ?? ''}'),
            Text('Date: ${DateFormat('yyyy-MM-dd').format(attendanceProv.selectedDate)}'),
            const Divider(height: 20),
            Text('• Present: $presentCount', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            Text('• Absent: $absentCount', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            Text('• Late: $lateCount', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
            Text('• Excused: $excusedCount', style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text(
              'Are you sure you want to lock and submit this attendance session?',
              style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Review'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              final teacher = Provider.of<AuthProvider>(context, listen: false).currentUser!;
              attendanceProv.saveActiveAttendance(teacher);
              Navigator.of(ctx).pop(); // Close dialog

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Attendance recorded & submitted successfully!'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                ),
              );

              Navigator.of(context).pop(); // Go back to teacher dashboard
            },
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Confirm & Save'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E293B),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProv = Provider.of<AttendanceProvider>(context);
    final activeClass = attendanceProv.activeClass;
    final date = attendanceProv.selectedDate;
    final records = attendanceProv.activeRecords;

    if (activeClass == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Take Attendance')),
        body: const Center(child: Text('No class selected.')),
      );
    }

    final filteredRecords = records.where((r) {
      final query = _searchQuery.toLowerCase();
      return r.studentName.toLowerCase().contains(query) ||
          r.rollNumber.toLowerCase().contains(query);
    }).toList();

    // Counts
    final presentCount = records.where((r) => r.status == AttendanceStatus.present).length;
    final absentCount = records.where((r) => r.status == AttendanceStatus.absent).length;
    final lateCount = records.where((r) => r.status == AttendanceStatus.late).length;
    final excusedCount = records.where((r) => r.status == AttendanceStatus.excused).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activeClass.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              DateFormat('EEE, MMM d, yyyy').format(date),
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: () {
              attendanceProv.markAllPresent();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All students marked as Present'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            icon: const Icon(Icons.done_all, color: Colors.greenAccent, size: 18),
            label: const Text(
              'Mark All Present',
              style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Real-time Summary Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryBadge('Present', '$presentCount', Colors.green),
                _buildSummaryBadge('Absent', '$absentCount', Colors.red),
                _buildSummaryBadge('Late', '$lateCount', Colors.amber.shade800),
                _buildSummaryBadge('Excused', '$excusedCount', Colors.purple),
              ],
            ),
          ),
          const Divider(height: 1),

          // Search Field
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search student by name or roll no...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ),

          // Roll Call Student List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: filteredRecords.length,
              itemBuilder: (context, index) {
                final record = filteredRecords[index];
                final isAbsentOrLate = record.status == AttendanceStatus.absent || record.status == AttendanceStatus.late;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                record.rollNumber,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.studentName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (record.remark.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.note_outlined, size: 13, color: Colors.orange),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              record.remark,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontStyle: FontStyle.italic,
                                                color: Colors.orange,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            if (isAbsentOrLate)
                              IconButton(
                                icon: const Icon(Icons.notification_important_outlined, color: Colors.red),
                                tooltip: 'Notify Parent/Guardian',
                                onPressed: () => _notifyParent(context, record),
                              ),

                            IconButton(
                              icon: Icon(
                                record.remark.isEmpty ? Icons.add_comment_outlined : Icons.comment_rounded,
                                color: record.remark.isEmpty ? Colors.grey : Colors.amber.shade800,
                                size: 20,
                              ),
                              tooltip: 'Add remark note',
                              onPressed: () => _showRemarkDialog(context, record),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Toggle Buttons Row (Present, Absent, Late, Excused)
                        Row(
                          children: [
                            _buildToggleChip(
                              context: context,
                              label: 'Present',
                              isSelected: record.status == AttendanceStatus.present,
                              color: const Color(0xFF2E7D32),
                              onTap: () => attendanceProv.updateStudentStatus(
                                record.studentId,
                                AttendanceStatus.present,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildToggleChip(
                              context: context,
                              label: 'Absent',
                              isSelected: record.status == AttendanceStatus.absent,
                              color: const Color(0xFFC62828),
                              onTap: () => attendanceProv.updateStudentStatus(
                                record.studentId,
                                AttendanceStatus.absent,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildToggleChip(
                              context: context,
                              label: 'Late',
                              isSelected: record.status == AttendanceStatus.late,
                              color: const Color(0xFFF57F17),
                              onTap: () => attendanceProv.updateStudentStatus(
                                record.studentId,
                                AttendanceStatus.late,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildToggleChip(
                              context: context,
                              label: 'Excused',
                              isSelected: record.status == AttendanceStatus.excused,
                              color: const Color(0xFF7B1FA2),
                              onTap: () => attendanceProv.updateStudentStatus(
                                record.studentId,
                                AttendanceStatus.excused,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Submit Action Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showSubmitConfirmation(context),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text(
                  'Save & Submit Attendance Session',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBadge(String title, String count, Color color) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildToggleChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : color.withOpacity(0.3),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
