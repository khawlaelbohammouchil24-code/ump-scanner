import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_attendance/interface.dart';
import 'package:qr_attendance/backend.dart';
import 'package:qr_attendance/features/qr_code/services/qr_validation_service.dart';

void main() {
  testWidgets('Welcome, student path and empty login', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomePage()));
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Étudiant'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Saisissez votre adresse e-mail.'), findsOneWidget);
    expect(find.text('Saisissez votre mot de passe.'), findsOneWidget);
  });
  testWidgets('Session configuration distinguishes duration and radius', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: QrSettingsPage(course: 'test', title: 'Mobile G1'),
      ),
    );
    expect(find.text('15 minutes'), findsOneWidget);
    expect(find.text('50 mètres'), findsOneWidget);
  });
  testWidgets('Registration exposes no teacher selector and hides password', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage(role: 'Étudiant')),
    );
    expect(find.text('Créer un compte étudiant'), findsOneWidget);
    expect(find.textContaining('teacher'), findsNothing);
    expect(
      tester.widgetList<TextField>(find.byType(TextField)).last.obscureText,
      isTrue,
    );
  });
  testWidgets('Teacher login offers no registration', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage(role: 'Enseignant')),
    );
    expect(find.text('Créer un compte étudiant'), findsNothing);
  });
  test('Demo accepts only loopback or private IPv4', () {
    for (final ip in ['127.0.0.1', '10.1.1.4', '172.31.0.2', '192.168.0.8']) {
      expect(validDemoHost(ip), true);
    }
    for (final ip in [
      '8.8.8.8',
      '172.32.0.2',
      '192.168.0.999',
      'localhost',
      '10.1.1.4:80',
    ]) {
      expect(validDemoHost(ip), false);
    }
  });
  test('Wrong credentials do not reveal account existence', () {
    expect(
      friendly(FirebaseAuthException(code: 'user-not-found')),
      friendly(FirebaseAuthException(code: 'wrong-password')),
    );
  });
  test('Reject old local QR and malformed codes', () {
    expect(QrValidationService.hasValidFormat('123:456'), isFalse);
    expect(
      QrValidationService.hasValidFormat('${"a" * 20}:${"b" * 48}'),
      isTrue,
    );
  });
}
