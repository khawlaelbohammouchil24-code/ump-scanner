import '../../../backend.dart';

import 'package:material_ui/material_ui.dart';

import '../../qr_code/screens/scan_qr_screen.dart';
import 'attendance_history_screen.dart';

class StudentDashboardScreen extends StatelessWidget {
  final String group;
  const StudentDashboardScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [logout()],
        title: const Text('Student Dashboard'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manage your attendance here.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            _buildMenuCard(
              context,
              icon: Icons.qr_code_scanner,
              title: 'Scan QR Code',
              subtitle: 'Scan your teacher’s attendance QR code',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanQrScreen()),
                );
              },
            ),

            const SizedBox(height: 15),

            _buildMenuCard(
              context,
              icon: Icons.history,
              title: 'Attendance History',
              subtitle: 'View your attendance records',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AttendanceHistoryScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            const Text(
              'My courses',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: group.isEmpty
                  ? const Text('Ask your administrator to assign your group.')
                  : rows(
                      db.collection('courses').where('group', isEqualTo: group),
                      (items) => ListView(
                        children: [
                          for (final c in items)
                            if (c['archived'] == false)
                              ListTile(
                                title: Text(c['module']),
                                subtitle: Text(group),
                              ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: Icon(icon, size: 30, color: Colors.blue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
