import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'backend.dart';
import 'interface.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: account.authStateChanges(),
    builder: (context, state) {
      if (state.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      final user = state.data;
      if (user == null) return const WelcomePage();
      return StreamBuilder<DocumentSnapshot<Data>>(
        key: ValueKey(user.uid),
        stream: db.collection('users').doc(user.uid).snapshots(),
        builder: (context, s) {
          final profile = s.data?.data();

          if (profile != null &&
              ['student', 'teacher'].contains(profile['role'])) {
            return DashboardPage(
              key: ValueKey(profile['role']),
              profile: profile,
            );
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
                      child: const Text('Activer mon compte étudiant'),
                    ),
            ),
          );
        },
      );
    },
  );
}
