import 'package:flutter_test/flutter_test.dart';
import 'package:qr_attendance/features/attendance/services/attendance_pdf_service.dart';
import 'package:qr_attendance/shared/models/attendance_record.dart';

void main() {
  for (final count in [0, 1, 120]) {
    test('PDF generation with $count students', () async {
      final bytes = await AttendancePdfService().buildReport(
        sessionId: 'mobile',
        records: List.generate(
          count,
          (index) => AttendanceRecord(
            studentId: 'student-$index',
            name: 'Demo $index',
            module: 'Mobile',
            group: 'G1',
            sessionId: 'mobile',
            attendanceTime: DateTime(2026, 10, 1, 9, 5),
          ),
        ),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(
        String.fromCharCodes(bytes.skip(bytes.length - 20)),
        contains('%%EOF'),
      );
    });
  }
}
