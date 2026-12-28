import 'dart:convert';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart' show FirebaseApp;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

typedef Data = Map<String, dynamic>;
typedef Row = QueryDocumentSnapshot<Data>;
String get uid => account.currentUser!.uid;
late final FirebaseFirestore db;
late final FirebaseAuth account;
late final FirebaseFunctions functions;
const localDemo = bool.fromEnvironment('UMP_DEMO');
Future<void> connectBackend(FirebaseApp app) async {
  account = FirebaseAuth.instanceFor(app: app);
  db = FirebaseFirestore.instanceFor(app: app);
  functions = FirebaseFunctions.instanceFor(app: app);
  if (localDemo) {
    const host = '127.0.0.1';
    await account.useAuthEmulator(host, 9099, automaticHostMapping: false);
    db.useFirestoreEmulator(host, 8080, automaticHostMapping: false);
    functions.useFunctionsEmulator(host, 5001, automaticHostMapping: false);
    // Keep Firebase authentication across reloads of the same demo.
  }
}

Future<Data> api(String op, [Data args = const {}]) async {
  // Android's callable SDK tries Firebase Installations with a synthetic
  // demo key. Keep emulator requests on USB loopback using the callable
  // protocol and the signed-in emulator user's ID token.
  if (localDemo && !kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final user = account.currentUser;
    if (user == null || account.app.options.projectId != 'demo-ump') {
      throw Exception('Sign in to the local demo first.');
    }
    final token = await user.getIdToken();
    if (token == null) throw Exception('Sign in again.');
    final request =
        http.Request(
            'POST',
            Uri.parse(
              'http://127.0.0.1:5001/demo-ump/us-central1/attendanceApi',
            ),
          )
          ..followRedirects = false
          ..headers['Content-Type'] = 'application/json'
          ..headers['Authorization'] = 'Bearer $token'
          ..body = jsonEncode({
            'data': {'op': op, ...args},
          });
    final response = await request
        .send()
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 30));
    final body = jsonDecode(response.body) as Data;
    if (response.statusCode != 200 || body['result'] is! Map) {
      throw Exception(body['error']?['message'] ?? 'Local request failed.');
    }
    return Data.from(body['result'] as Map);
  }
  final result = await functions.httpsCallable('attendanceApi').call({
    'op': op,
    ...args,
  });
  return Data.from(result.data as Map);
}

String friendly(Object error) {
  if (error is FirebaseFunctionsException &&
      error.code != 'internal' &&
      error.code != 'unavailable') {
    return error.message ?? 'Request failed. Try again.';
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a stronger password.',
      'email-already-in-use' => 'This email is already registered.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Check your email and password.',
      'too-many-requests' => 'Too many attempts. Try later.',
      'permission-denied' => 'Access denied. Check your account.',
      _ => 'Service unavailable. Check your connection and try again.',
    };
  }
  return error.toString().replaceFirst('Exception: ', '');
}

void notice(BuildContext context, Object error) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(friendly(error))));
}

Widget logout() => IconButton(
  tooltip: 'Sign out',
  onPressed: () => account.signOut(),
  icon: const Icon(Icons.logout),
);
Widget rows(Query<Data> query, Widget Function(List<Row>) render) =>
    StreamBuilder<QuerySnapshot<Data>>(
      stream: query.snapshots(),
      builder: (context, s) {
        if (s.hasError) return Center(child: Text(friendly(s.error!)));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        return render(s.data!.docs.toList());
      },
    );
String date(Timestamp t) => t.toDate().toLocal().toString().split('.').first;
