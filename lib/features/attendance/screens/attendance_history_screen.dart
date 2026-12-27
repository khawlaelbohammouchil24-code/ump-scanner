import '../../../backend.dart';

import 'package:material_ui/material_ui.dart';

class AttendanceHistoryScreen extends StatelessWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History'),
        centerTitle: true,
      ),
      body: rows(db.collection('attendance').where('student', isEqualTo: uid), (
        items,
      ) {
        items.sort((a, b) => b['time'].compareTo(a['time']) as int);
        if (items.isNotEmpty) {
          return ListView(
            children: [
              for (final r in items)
                ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text("${r['module']} • ${r['group']}"),
                  subtitle: Text(date(r['time'])),
                ),
            ],
          );
        }
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history, size: 70, color: Colors.blue.shade200),
                const SizedBox(height: 20),
                const Text(
                  'No attendance records yet',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your attendance records will appear here '
                  'after you scan a QR code successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
