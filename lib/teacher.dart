import 'package:material_ui/material_ui.dart';

import 'backend.dart';
import 'interface.dart';
import 'brand.dart';
import 'features/qr_code/screens/generate_qr_screen.dart';
import 'features/attendance/screens/attendance_list_screen.dart';
import 'features/attendance/services/attendance_service.dart';

class Teacher extends StatefulWidget {
  const Teacher({super.key, required this.groups, this.history = false});
  final bool history;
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
    appBar: widget.history
        ? null
        : AppBar(title: const Text('Choisir un cours')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        if (!widget.history) ...[
          Text('Mes cours', style: Theme.of(context).textTheme.titleLarge),
          if (widget.groups.isEmpty)
            const Text('Demandez une affectation de groupe.')
          else ...[
            TextField(
              decoration: const InputDecoration(labelText: 'Module'),
              onChanged: (v) => module = v,
            ),
            DropdownButton<String>(
              hint: const Text('Groupe'),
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
              child: const Text('Créer un cours'),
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
                        leading: const Icon(Icons.play_arrow, color: orange),
                        title: Text("${c['module']} • ${c['group']}"),
                        onTap: () => open(
                          QrSettingsPage(
                            course: c.id,
                            title: "${c['module']} • ${c['group']}",
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Archiver le cours',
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
        ] else ...[
          Text(
            'Historique • Choisissez une séance pour le PDF',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          rows(db.collection('sessions').where('teacher', isEqualTo: uid), (
            items,
          ) {
            if (items.isEmpty) return const Text('Aucune séance.');
            items.sort((a, b) => b['started'].compareTo(a['started']) as int);
            return Column(
              children: [
                for (final s in items)
                  ListTile(
                    title: Text("${s['module']} • ${s['group']}"),
                    subtitle: Text(
                      "Début ${date(s['started'])}\nFin prévue ${date(s['end'])} • ${s['radius']} m",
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
                            tooltip: 'Reprendre le QR',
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
      ],
    ),
  );
}
