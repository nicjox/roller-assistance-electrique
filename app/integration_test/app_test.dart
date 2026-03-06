import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("Navigation vers la page trajet", (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    final Finder boutonTrajet = find.text('Trajet');
    expect(boutonTrajet, findsOneWidget);

    await tester.tap(boutonTrajet);

    await tester.pumpAndSettle();

    expect(find.text('Historique'), findsOneWidget);
  });
}