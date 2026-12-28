class AttendanceRecord {
  final String module, group;
  final String studentId;
  final String? name;
  final String sessionId;
  final DateTime attendanceTime;

  const AttendanceRecord({
    required this.studentId,
    this.name,
    this.module = '',
    this.group = '',
    required this.sessionId,
    required this.attendanceTime,
  });
}
