class AttendanceRecord {
  final String studentId;
  final String? name;
  final String sessionId;
  final DateTime attendanceTime;

  const AttendanceRecord({
    required this.studentId,
    this.name,
    required this.sessionId,
    required this.attendanceTime,
  });
}
