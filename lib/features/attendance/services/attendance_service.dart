import '../../../shared/models/attendance_record.dart';

class AttendanceService {
  // Stores attendance records for each session.
  final Map<String, List<AttendanceRecord>> _attendanceRecords = {};

  // Check whether a student has already attended a session.
  bool hasAlreadyAttended({
    required String studentId,
    required String sessionId,
  }) {
    final records = _attendanceRecords[sessionId] ?? [];

    return records.any((record) => record.studentId == studentId);
  }

  // Register a student's attendance.
  bool registerAttendance({
    required String studentId,
    required String sessionId,
  }) {
    if (hasAlreadyAttended(studentId: studentId, sessionId: sessionId)) {
      return false;
    }

    final record = AttendanceRecord(
      studentId: studentId,
      sessionId: sessionId,
      attendanceTime: DateTime.now(),
    );

    _attendanceRecords.putIfAbsent(sessionId, () => []).add(record);

    return true;
  }

  // Get all attendance records for a session.
  List<AttendanceRecord> getAttendanceForSession({required String sessionId}) {
    return List.unmodifiable(_attendanceRecords[sessionId] ?? []);
  }

  // Get the total number of registered students.
  int getAttendanceCount({required String sessionId}) {
    return _attendanceRecords[sessionId]?.length ?? 0;
  }
}
