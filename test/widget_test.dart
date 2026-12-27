import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_attendance/auth.dart';
import 'package:qr_attendance/backend.dart';
import 'package:qr_attendance/features/qr_code/services/qr_validation_service.dart';

void main() {
  testWidgets('Registration exposes no teacher selector and hides password', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Login()));
    expect(find.text('Create student account'), findsOneWidget);
    expect(find.textContaining('teacher'), findsNothing);
    expect(
      tester.widgetList<TextField>(find.byType(TextField)).last.obscureText,
      isTrue,
    );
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
