import 'package:material_ui/material_ui.dart';

import '../../../shared/models/attendance_record.dart';
import '../services/attendance_service.dart';
import '../services/attendance_pdf_service.dart';

class AttendanceListScreen extends StatelessWidget {
  final String sessionId;
  final AttendanceService attendanceService;

  static final AttendancePdfService pdfService = AttendancePdfService();

  const AttendanceListScreen({
    super.key,
    required this.sessionId,
    required this.attendanceService,
  });

  Future<void> exportPdf(List<AttendanceRecord> records) async {
    await pdfService.exportAttendance(sessionId: sessionId, records: records);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AttendanceRecord>>(
      stream: attendanceService.getAttendanceForSession(sessionId: sessionId),
      builder: (context, s) {
        if (s.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Cannot load attendance. Check your connection.'),
            ),
          );
        }
        final records = s.data ?? <AttendanceRecord>[];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Attendance List'),
            centerTitle: true,
            actions: [
              IconButton(
                onPressed: records.isEmpty ? null : () => exportPdf(records),
                icon: const Icon(Icons.picture_as_pdf),
                tooltip: 'Export PDF',
              ),
            ],
          ),
          body: !s.hasData
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Total students: ${records.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: records.isEmpty
                          ? const Center(
                              child: Text('No attendance records yet.'),
                            )
                          : ListView.builder(
                              itemCount: records.length,
                              itemBuilder: (context, index) {
                                final record = records[index];

                                return ListTile(
                                  leading: const Icon(
                                    Icons.person,
                                    color: Colors.blue,
                                  ),
                                  title: Text(record.name ?? record.studentId),
                                  subtitle: Text(
                                    'Session: ${record.sessionId}\n'
                                    'Date: ${record.attendanceTime.day}/'
                                    '${record.attendanceTime.month}/'
                                    '${record.attendanceTime.year}',
                                  ),
                                  trailing: const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
