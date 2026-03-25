import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app/main.dart' as app;
import 'package:app/services/battery_service.dart';

// Même problème que les widget tests : pumpAndSettle() boucle indéfiniment
// à cause des animations de la SpeedGauge. On pump() une durée fixe.
Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 600));
}

// Les transitions Navigator.push() (slide) nécessitent plusieurs frames pour
// se terminer. On pompe par petits pas jusqu'à 1 seconde au total.
Future<void> pumpNavigation(WidgetTester tester) async {
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    BatteryService.instance.clear();
  });

  // ══════════════════════════════════════════
  // Navigation complète
  // ══════════════════════════════════════════
  group('Navigation complète', () {
    testWidgets('Stat → Trajet → Entretien → Apprentissage → retour Dashboard', (tester) async {
      app.main();
      await settle(tester);

      // Aller sur Trajet
      await tester.tap(find.text('Trajet'));
      await settle(tester);
      // Texte réellement affiché dans trajet.dart
      expect(find.text('Planifier un trajet'), findsOneWidget);

      // Aller sur Entretien
      await tester.tap(find.text('Entretien'));
      await settle(tester);
      expect(find.text('Entretien'), findsWidgets);

      // Aller sur Apprentissage
      await tester.tap(find.text('Apprentissage'));
      await settle(tester);
      expect(find.text('Votre progression'), findsOneWidget);

      // Revenir sur Dashboard
      await tester.tap(find.text('Dashboard'));
      await settle(tester);
      expect(find.text('Batterie'), findsOneWidget);
    });

    testWidgets('accès SAV depuis AppBar puis retour', (tester) async {
      app.main();
      await settle(tester);

      await tester.tap(find.byIcon(Icons.support_agent));
      // Navigator.push() déclenche une animation de slide — on pompe par frames
      await pumpNavigation(tester);
      expect(find.text('Support & Contact'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await pumpNavigation(tester);
      expect(find.text('Smart roller'), findsOneWidget);
    });
  });

  // ══════════════════════════════════════════
  // Flux BLE → Dashboard
  // ══════════════════════════════════════════
  group('Flux BLE vers Dashboard', () {
    testWidgets('connexion BLE → AppBar passe à Connecté', (tester) async {
      app.main();
      await settle(tester);

      BatteryService.instance.setBattery(percent: 72, name: 'Roller G');
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Connecté'), findsOneWidget);
    });

    testWidgets('connexion BLE → batterie affichée sur StatPage', (tester) async {
      app.main();
      await settle(tester);

      BatteryService.instance.setBattery(percent: 72, name: 'Roller Test');
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('Valeurs simulées en attente de connexion BLE'),
        findsNothing,
      );
      expect(find.textContaining('Roller Test'), findsOneWidget);
    });

    testWidgets('déconnexion BLE → AppBar repasse à Déconnecté', (tester) async {
      app.main();
      await settle(tester);

      BatteryService.instance.setBattery(percent: 72, name: 'Roller G');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Connecté'), findsOneWidget);

      BatteryService.instance.clear();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Déconnecté'), findsOneWidget);
    });

    testWidgets('déconnexion → "Valeurs simulées" réapparaît', (tester) async {
      app.main();
      await settle(tester);

      BatteryService.instance.setBattery(percent: 60);
      await tester.pump(const Duration(milliseconds: 300));

      BatteryService.instance.clear();
      await tester.pump(const Duration(milliseconds: 300));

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
      await settle(tester);

      await tester.tap(find.text('Trajet'));
      await settle(tester);

      await tester.tap(find.text('Calculer l\'itinéraire'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Veuillez remplir les deux champs'), findsOneWidget);
    });
  });
}
