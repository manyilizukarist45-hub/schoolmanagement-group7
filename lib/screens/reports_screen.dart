import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:universal_html/html.dart' as html;
import '../providers/attendance_provider.dart';
import '../models/attendance_record.dart';
import '../widgets/app_drawer.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _timeFrame = 'daily'; // 'daily', 'weekly', 'monthly'
  String _selectedClassId = 'all';

  String _generateCsv(List<ClassAttendanceSession> sessions) {
    final buffer = StringBuffer();
    buffer.writeln('SessionID,ClassName,TeacherName,Date,TotalStudents,Present,Absent,Late,Excused,AttendanceRate(%)');
    for (var s in sessions) {
      final dateStr = DateFormat('yyyy-MM-dd').format(s.date);
      buffer.writeln(
        '${s.id},"${s.className}","${s.teacherName}",$dateStr,${s.total},${s.presentCount},${s.absentCount},${s.lateCount},${s.excusedCount},${s.attendancePercentage.toStringAsFixed(1)}%',
      );
    }
    return buffer.toString();
  }

  void _showExportDialog(BuildContext context, List<ClassAttendanceSession> sessions, double avgPct) {
    final csvData = _generateCsv(sessions);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.download_rounded, color: Colors.blue),
            SizedBox(width: 8),
            Text('Export & Save Report'),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Time Period: ${_timeFrame.toUpperCase()}'),
                Text('Class Scope: ${_selectedClassId == 'all' ? 'All Classes' : _selectedClassId}'),
                Text('Total Sessions Included: ${sessions.length}'),
                Text('Overall Attendance: ${avgPct.toStringAsFixed(1)}%'),
                const Divider(height: 20),
                const Text(
                  'CSV Document Preview:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: SelectableText(
                    csvData,
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csvData));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('CSV Report copied to clipboard!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy Text'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              // Trigger browser file download (Save As / Download prompt)
              final bytes = utf8.encode(csvData);
              final blob = html.Blob([bytes]);
              final url = html.Url.createObjectUrlFromBlob(blob);
              final anchor = html.AnchorElement(href: url)
                ..setAttribute('download', 'Attendance_Report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv')
                ..click();
              html.Url.revokeObjectUrl(url);

              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report document downloaded successfully! Check your downloads folder.'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 4),
                ),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Download File (Save As)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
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
    final sessions = attendanceProv.getFilteredSessions(
      timeFrame: _timeFrame,
      classId: _selectedClassId,
    );

    int totalMarked = 0;
    int totalPresent = 0;
    int totalAbsent = 0;
    int totalLate = 0;
    int totalExcused = 0;

    for (var s in sessions) {
      totalPresent += s.presentCount;
      totalAbsent += s.absentCount;
      totalLate += s.lateCount;
      totalExcused += s.excusedCount;
      totalMarked += s.total;
    }

    double attendancePct = totalMarked == 0
        ? 0.0
        : ((totalPresent + totalExcused) / totalMarked) * 100;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Automated Attendance Reports'),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Export Report',
            onPressed: () => _showExportDialog(context, sessions, attendancePct),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Filter Controls Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Report Filters',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'daily', label: Text('Daily')),
                              ButtonSegment(value: 'weekly', label: Text('Weekly')),
                              ButtonSegment(value: 'monthly', label: Text('Monthly')),
                            ],
                            selected: {_timeFrame},
                            onSelectionChanged: (newSelection) {
                              setState(() {
                                _timeFrame = newSelection.first;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedClassId,
                      decoration: InputDecoration(
                        labelText: 'Filter by Class',
                        prefixIcon: const Icon(Icons.filter_alt_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                      ),
                      items: [
                        const DropdownMenuItem(value: 'all', child: Text('All Classes')),
                        ...attendanceProv.allClasses.map(
                          (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedClassId = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Visual Summary Progress Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: const Color(0xFF1E293B),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Attendance Performance Rate',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${attendancePct.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: attendancePct / 100,
                        minHeight: 12,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          attendancePct >= 80 ? Colors.greenAccent : Colors.amberAccent,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Breakdown Grid Counters
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn('Present', '$totalPresent', Colors.greenAccent),
                        _buildStatColumn('Absent', '$totalAbsent', Colors.redAccent),
                        _buildStatColumn('Late', '$totalLate', Colors.amberAccent),
                        _buildStatColumn('Excused', '$totalExcused', Colors.purpleAccent),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Sessions Detailed Breakdown Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recorded Sessions (${sessions.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showExportDialog(context, sessions, attendancePct),
                  icon: const Icon(Icons.file_download_outlined, size: 18),
                  label: const Text('Export Report'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (sessions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(
                  child: Text(
                    'No attendance data found for selected period/class filters.',
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  final dateStr = DateFormat('yyyy-MM-dd (EEEE)').format(session.date);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        child: Text(
                          '${session.attendancePercentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ),
                      title: Text(
                        session.className,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Date: $dateStr • Teacher: ${session.teacherName}'),
                      children: [
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Student Breakdown:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...session.studentRecords.map(
                                (r) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${r.rollNumber}. ${r.studentName}'),
                                      Row(
                                        children: [
                                          if (r.remark.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(right: 8.0),
                                              child: Text(
                                                '(${r.remark})',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontStyle: FontStyle.italic,
                                                  color: Colors.orange,
                                                ),
                                              ),
                                            ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getStatusBgColor(r.status),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              r.status.label,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: _getStatusFgColor(r.status),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Color _getStatusBgColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return Colors.green.shade100;
      case AttendanceStatus.absent:
        return Colors.red.shade100;
      case AttendanceStatus.late:
        return Colors.amber.shade100;
      case AttendanceStatus.excused:
        return Colors.purple.shade100;
    }
  }

  Color _getStatusFgColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return Colors.green.shade900;
      case AttendanceStatus.absent:
        return Colors.red.shade900;
      case AttendanceStatus.late:
        return Colors.amber.shade900;
      case AttendanceStatus.excused:
        return Colors.purple.shade900;
    }
  }
}
