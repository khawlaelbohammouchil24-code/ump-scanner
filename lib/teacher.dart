import 'package:material_ui/material_ui.dart';

import 'backend.dart';
import 'features/qr_code/screens/generate_qr_screen.dart';
import 'features/attendance/screens/attendance_list_screen.dart';
import 'features/attendance/services/attendance_service.dart';

class Teacher extends StatefulWidget {
  const Teacher({super.key, required this.groups});
  final List<String> groups;
  @override
  State<Teacher> createState() => _TeacherState();
}

class _TeacherState extends State<Teacher> {
  String module = '';
  String? group;
  bool busy = false;
  Future<void> change(String op, Data args) async {
    setState(() => busy = true);
    try {
      await api(op, args);
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('UMP Scanner • Teacher'),
      actions: [logout()],
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Courses', style: Theme.of(context).textTheme.titleLarge),
        if (widget.groups.isEmpty)
          const Text('Ask the administrator to assign groups.')
        else ...[
          TextField(
            decoration: const InputDecoration(labelText: 'Module'),
            onChanged: (v) => module = v,
          ),
          DropdownButton<String>(
            hint: const Text('Group'),
            value: widget.groups.contains(group) ? group : null,
            items: [
              for (final g in widget.groups.toSet())
                DropdownMenuItem(value: g, child: Text(g)),
            ],
            onChanged: (v) => setState(() => group = v),
          ),
          FilledButton(
            onPressed: busy || !widget.groups.contains(group)
                ? null
                : () => change('course', {'module': module, 'group': group}),
            child: const Text('Add course'),
          ),
        ],
        rows(
          db.collection('courses').where('teacher', isEqualTo: uid),
          (items) => Column(
            children: [
              for (final c in items)
                if (c['archived'] == false)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.play_arrow, color: Colors.blue),
                      title: Text("${c['module']} • ${c['group']}"),
                      onTap: () => open(GenerateQrScreen(course: c.id)),
                      trailing: IconButton(
                        tooltip: 'Archive course',
                        onPressed: busy
                            ? null
                            : () => change('archive', {'id': c.id}),
                        icon: const Icon(Icons.archive_outlined),
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const Divider(),
        Text(
          'Sessions & history',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        rows(db.collection('sessions').where('teacher', isEqualTo: uid), (
          items,
        ) {
          items.sort((a, b) => b['started'].compareTo(a['started']) as int);
          return Column(
            children: [
              for (final s in items)
                ListTile(
                  title: Text("${s['module']} • ${s['group']}"),
                  subtitle: Text(
                    "Started ${date(s['started'])}\nUntil ${date(s['end'])} • ${s['radius']} m",
                  ),
                  onTap: () => open(
                    AttendanceListScreen(
                      sessionId: s.id,
                      attendanceService: AttendanceService(),
                    ),
                  ),
                  trailing:
                      s['active'] == true &&
                          s['end'].toDate().isAfter(DateTime.now()) == true
                      ? IconButton(
                          tooltip: 'Resume QR',
                          icon: const Icon(Icons.qr_code),
                          onPressed: () => open(
                            GenerateQrScreen(
                              course: s['course'],
                              session: s.id,
                            ),
                          ),
                        )
                      : const Icon(Icons.history),
                ),
            ],
          );
        }),
      ],
    ),
  );
}
