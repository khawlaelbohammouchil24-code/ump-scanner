// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ump_scanner/main.dart';

void main() {
  testWidgets('student can validate login and edit profile', (
    tester,
  ) async {
    await tester.pumpWidget(const UmpScannerApp());

    expect(find.text('Commencer'), findsOneWidget);

    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();

    expect(find.text('Qui êtes-vous ?'), findsOneWidget);
    expect(find.text('Enseignant'), findsOneWidget);

    await tester.tap(find.text('Étudiant'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Saisissez votre adresse e-mail.'), findsOneWidget);
    expect(find.text('Saisissez votre mot de passe.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'testpass123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Bonjour, Étudiant 👋'), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Informations personnelles'), findsOneWidget);

    await tester.tap(find.byTooltip('Modifier le profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Samira Test');
    await tester.enterText(find.byType(TextFormField).at(1), 'samira@example.com');
    await tester.ensureVisible(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Samira Test'), findsNWidgets(2));
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour, Samira Test 👋'), findsOneWidget);
  });
}
