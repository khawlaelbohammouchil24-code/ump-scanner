import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'backend.dart';
import 'features/attendance/screens/student_dashboard_screen.dart';
import 'teacher.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, state) {
      if (state.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      final user = state.data;
      if (user == null) return const Login();
      return StreamBuilder<DocumentSnapshot<Data>>(
        key: ValueKey(user.uid),
        stream: db.collection('users').doc(user.uid).snapshots(),
        builder: (context, s) {
          final profile = s.data?.data();
          if (profile?['role'] == 'teacher') {
            return Teacher(groups: List<String>.from(profile?['groups'] ?? []));
          }
          if (profile?['role'] == 'student') {
            return StudentDashboardScreen(group: profile?['group'] ?? '');
          }
          return Scaffold(
            appBar: AppBar(actions: [logout()]),
            body: Center(
              child: s.hasError
                  ? Text(friendly(s.error!))
                  : !s.hasData
                  ? const CircularProgressIndicator()
                  : FilledButton(
                      onPressed: () async {
                        try {
                          await api('register');
                        } catch (e) {
                          if (context.mounted) notice(context, e);
                        }
                      },
                      child: const Text('Activate student account'),
                    ),
            ),
          );
        },
      );
    },
  );
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String email = '', password = '', error = '';
  bool busy = false;
  Future<void> submit(bool create) async {
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final auth = FirebaseAuth.instance;
      if (create) {
        await auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await api('register');
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      }
    } catch (e) {
      if (mounted) setState(() => error = friendly(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: AutofillGroup(
          child: Column(
            children: [
              const Icon(Icons.qr_code_2, size: 72, color: Colors.blue),
              Text(
                'UMP SCANNER',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onChanged: (v) => email = v,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                onChanged: (v) => password = v,
              ),
              const SizedBox(height: 20),
              if (error.isNotEmpty)
                Text(error, style: const TextStyle(color: Colors.red)),
              if (busy)
                const LinearProgressIndicator()
              else ...[
                FilledButton(
                  onPressed: () => submit(false),
                  child: const Text('Sign in'),
                ),
                TextButton(
                  onPressed: () => submit(true),
                  child: const Text('Create student account'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
