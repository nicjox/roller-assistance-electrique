import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app/main.dart' as app;
import 'package:app/services/battery_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    BatteryService.instance.clear();
  });

  // ══════════════════════════════════════════
  // Navigation complète
  // ══════════════════════════════════════════
  group('Navigation complète', () {
    testWidgets('Stat → Trajet → Entretien → retour Dashboard', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Aller sur Trajet
      await tester.tap(find.text('Trajet'));
      await tester.pumpAndSettle();
      expect(find.text('Itinéraire'), findsOneWidget);

      // Aller sur Entretien
      await tester.tap(find.text('Entretien'));
      await tester.pumpAndSettle();
      expect(find.text('Entretien'), findsWidgets);

      // Revenir sur Dashboard
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      expect(find.text('Batterie'), findsOneWidget);
    });

    testWidgets('accès SAV depuis AppBar puis retour', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.support_agent));
      await tester.pumpAndSettle();
      expect(find.text('Support & Contact'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Smart roller'), findsOneWidget);
    });
  });

  // ══════════════════════════════════════════
  // Flux BLE → Dashboard
  // ══════════════════════════════════════════
  group('Flux BLE vers Dashboard', () {
    testWidgets('connexion BLE → AppBar passe à Connecté', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Simuler la connexion BLE
      BatteryService.instance.setBattery(percent: 72, name: 'Roller G');
      await tester.pumpAndSettle();

      expect(find.text('Connecté'), findsOneWidget);
    });

    testWidgets('connexion BLE → batterie affichée sur StatPage', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      BatteryService.instance.setBattery(percent: 72, name: 'Roller Test');
      await tester.pumpAndSettle();

      // Le texte "Valeurs simulées" disparaît
      expect(
        find.text('Valeurs simulées en attente de connexion BLE'),
        findsNothing,
      );

      // Le nom de l'appareil est visible
      expect(find.textContaining('Roller Test'), findsOneWidget);
    });

    testWidgets('déconnexion BLE → AppBar repasse à Déconnecté', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      BatteryService.instance.setBattery(percent: 72, name: 'Roller G');
      await tester.pumpAndSettle();
      expect(find.text('Connecté'), findsOneWidget);

      BatteryService.instance.clear();
      await tester.pumpAndSettle();
      expect(find.text('Déconnecté'), findsOneWidget);
    });

    testWidgets('déconnexion → "Valeurs simulées" réapparaît', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      BatteryService.instance.setBattery(percent: 60);
      await tester.pumpAndSettle();

      BatteryService.instance.clear();
      await tester.pumpAndSettle();

      expect(
        find.text('Valeurs simulées en attente de connexion BLE'),
        findsOneWidget,
      );
    });
  });

  // ══════════════════════════════════════════
  // TrajetPage — validation UI
  // ══════════════════════════════════════════
  group('TrajetPage - validation des champs', () {
    testWidgets('calculer sans remplir les champs affiche une erreur', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trajet'));
      await tester.pumpAndSettle();

      // Taper sur le bouton Calculer sans remplir
      await tester.tap(find.text('Calculer l\'itinéraire'));
      await tester.pumpAndSettle();

      expect(find.text('Veuillez remplir les deux champs'), findsOneWidget);
    });
  });
}
