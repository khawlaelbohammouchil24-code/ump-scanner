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
const emulatorHost = String.fromEnvironment(
  'UMP_EMULATOR_HOST',
  defaultValue: '127.0.0.1',
);
bool validDemoHost(String host) {
  if (host == '127.0.0.1') return true;
  final parts = host.split('.');
  if (parts.length != 4 ||
      parts.any(
        (p) =>
            !RegExp(r'^(0|[1-9][0-9]{0,2})$').hasMatch(p) || int.parse(p) > 255,
      )) {
    return false;
  }
  final second = int.parse(parts[1]);
  return parts.first == '10' ||
      (parts.first == '172' && second >= 16 && second <= 31) ||
      (parts.first == '192' && second == 168);
}

const localDemo = bool.fromEnvironment('UMP_DEMO');
Future<void> connectBackend(FirebaseApp app) async {
  account = FirebaseAuth.instanceFor(app: app);
  db = FirebaseFirestore.instanceFor(app: app);
  functions = FirebaseFunctions.instanceFor(app: app);
  if (localDemo) {
    const host = emulatorHost;
    if (!validDemoHost(host)) throw ArgumentError('Adresse locale incorrecte');
    await account.useAuthEmulator(host, 9099, automaticHostMapping: false);
    db.useFirestoreEmulator(host, 8080, automaticHostMapping: false);
    functions.useFunctionsEmulator(host, 5001, automaticHostMapping: false);
    // Keep Firebase authentication across reloads of the same demo.
  }
}

Future<Data> api(String op, [Data args = const {}]) async {
  // Android's callable SDK tries Firebase Installations with a synthetic
  // demo key. Keep emulator requests on the selected demo host using the callable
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
              'http://$emulatorHost:5001/demo-ump/us-central1/attendanceApi',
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
    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Data;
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
  const offline = 'Service indisponible. Vérifiez le réseau et le serveur.';
  if (error is FirebaseException && error is! FirebaseFunctionsException) {
    return switch (error.code) {
      'invalid-email' => 'Adresse e-mail invalide.',
      'weak-password' => 'Choisissez un mot de passe plus robuste.',
      'email-already-in-use' => 'Cette adresse est déjà utilisée.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-login-credentials' =>
        'Vérifiez votre adresse et votre mot de passe.',
      'too-many-requests' => 'Trop de tentatives. Réessayez plus tard.',
      'permission-denied' => 'Accès refusé.',
      _ => offline,
    };
  }
  final message = error is FirebaseFunctionsException
      ? error.message
      : error.toString().replaceFirst('Exception: ', '');
  return switch (message) {
    'GPS accuracy insufficient.' ||
    'GPS signal is not accurate enough. Please try again in an open area.' =>
      'GPS imprécis. Réessayez près d’une fenêtre ou à l’extérieur.',
    'Please enable your GPS.' => 'Activez la localisation.',
    'Location permission denied.' ||
    'Location permission permanently denied. Please enable it in settings.' =>
      'Autorisez la position précise dans les paramètres.',
    'Your GPS location is outdated. Please try again.' =>
      'Position trop ancienne. Réessayez.',
    'Session closed or expired.' => 'Séance fermée ou expirée.',
    'Invalid QR code.' || 'Invalid or expired QR. Scan again.' =>
      'QR incorrect ou expiré. Scannez le nouveau QR.',
    'Too far from the classroom.' => 'Vous êtes hors du rayon autorisé.',
    'Attendance already recorded.' => 'Présence déjà enregistrée.',
    'You are not in this group.' ||
    'Group not assigned.' ||
    'Group no longer assigned.' => 'Groupe non autorisé.',
    'Account not authorized.' || 'Not your session.' => 'Accès refusé.',
    'Invalid name.' => 'Nom invalide (1 à 80 caractères).',
    'Course unavailable.' => 'Cours indisponible.',
    'Enter a module and group (1–80 characters).' =>
      'Indiquez un module et un groupe (1 à 80 caractères).',
    _ => offline,
  };
}

void notice(BuildContext context, Object error) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(friendly(error))));
}

Widget logout() => IconButton(
  tooltip: 'Se déconnecter',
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
