class AttendanceRecord {
  final String studentId;
  final String sessionId;
  final DateTime attendanceTime;

  const AttendanceRecord({
    required this.studentId,
    required this.sessionId,
    required this.attendanceTime,
  });
}
