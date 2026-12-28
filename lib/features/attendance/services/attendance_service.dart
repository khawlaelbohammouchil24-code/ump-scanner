import '../../../backend.dart';
import '../../../shared/models/attendance_record.dart';

class AttendanceService {
  Stream<List<AttendanceRecord>> getAttendanceForSession({
    required String sessionId,
  }) => db
      .collection('attendance')
      .where('teacher', isEqualTo: uid)
      .where('session', isEqualTo: sessionId)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            AttendanceRecord(
              module: d['module'],
              group: d['group'],
              studentId: d['student'],
              name: d.data()['name'],
              sessionId: sessionId,
              attendanceTime: d['time'].toDate().toLocal(),
            ),
        ],
      );
}
