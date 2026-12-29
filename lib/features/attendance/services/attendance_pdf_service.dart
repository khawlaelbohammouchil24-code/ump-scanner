import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../shared/models/attendance_record.dart';

class AttendancePdfService {
  Future<void> exportAttendance({
    required String sessionId,
    required List<AttendanceRecord> records,
  }) async {
    final bytes = await buildReport(sessionId: sessionId, records: records);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  Future<Uint8List> buildReport({
    required String sessionId,
    required List<AttendanceRecord> records,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'Attendance Report',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          if (records.isNotEmpty)
            pw.Text(
              "Module: ${records.first.module} / Groupe: ${records.first.group}",
            ),
          pw.Text('Session ID: $sessionId'),
          pw.Text('Total students: ${records.length}'),
          pw.SizedBox(height: 20),
          if (records.isEmpty)
            pw.Text('No attendance records available.')
          else
            pw.TableHelper.fromTextArray(
              headers: [
                'Student',
                'Student ID',
                'Attendance Date',
                'Attendance Time',
              ],
              data: records.map((record) {
                final time = record.attendanceTime;

                return [
                  record.name == record.studentId ? '-' : record.name ?? '-',
                  record.studentId,
                  '${time.day}/${time.month}/${time.year}',
                  '${time.hour.toString().padLeft(2, '0')}:'
                      '${time.minute.toString().padLeft(2, '0')}',
                ];
              }).toList(),
            ),
        ],
      ),
    );

    return pdf.save();
  }
}
