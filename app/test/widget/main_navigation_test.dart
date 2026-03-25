import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/main.dart';
import 'package:app/services/battery_service.dart';

// pumpAndSettle() ne termine jamais quand l'UI contient des animations en boucle
// (SpeedGauge via CustomPainter). On utilise pump() avec une durée fixe à la place.
Future<void> pumpApp(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump(const Duration(milliseconds: 500));
}

// Les transitions Navigator.push() (slide) nécessitent plusieurs frames pour
// se terminer. On pompe par petits pas jusqu'à 1 seconde au total.
Future<void> pumpNavigation(WidgetTester tester) async {
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() {
    BatteryService.instance.clear();
  });

  group('MainNavigation - rendu initial', () {
    testWidgets('affiche le titre Smart roller dans l\'AppBar', (tester) async {
      await pumpApp(tester, const MyApp());
      expect(find.text('Smart roller'), findsOneWidget);
    });

    testWidgets('affiche "Déconnecté" quand BLE non connecté', (tester) async {
      await pumpApp(tester, const MyApp());
      expect(find.text('Déconnecté'), findsOneWidget);
    });

    testWidgets('affiche "Connecté" quand BatteryService a un level', (tester) async {
      BatteryService.instance.setBattery(percent: 80, name: 'Roller G');
      await pumpApp(tester, const MyApp());
      expect(find.text('Connecté'), findsOneWidget);
    });

    testWidgets('l\'icône Bluetooth est présente dans l\'AppBar', (tester) async {
      await pumpApp(tester, const MyApp());
      expect(find.byIcon(Icons.bluetooth), findsOneWidget);
    });
  });

  group('MainNavigation - navigation par onglets', () {
    testWidgets('tap sur "Trajet" affiche la TrajetPage', (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.tap(find.text('Trajet'));
      await tester.pump(const Duration(milliseconds: 300));
      // Texte réellement présent dans trajet.dart
      expect(find.text('Planifier un trajet'), findsOneWidget);
    });

    testWidgets('tap sur "Entretien" affiche la EntretienPage', (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.tap(find.text('Entretien'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Entretien'), findsWidgets);
    });

    testWidgets('tap sur "Dashboard" revient à la StatPage', (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.tap(find.text('Trajet'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Dashboard'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Distance'), findsOneWidget);
    });
  });

  group('MainNavigation - bouton retour', () {
    testWidgets('bouton retour revient à la page précédente', (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.tap(find.text('Trajet'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.speed_outlined), findsOneWidget);
    });
  });

  group('MainNavigation - accès Bluetooth', () {
    testWidgets('tap sur icône Bluetooth ouvre la BluetoothScanPage', (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.tap(find.byIcon(Icons.bluetooth));
      // Navigator.push() déclenche une animation de slide — on pompe par frames
      await pumpNavigation(tester);
      expect(find.text('Appareillage Bluetooth'), findsOneWidget);
    });
  });

  group('StatPage - batterie', () {
    testWidgets('affiche le texte valeurs simulées quand non connecté', (tester) async {
      await pumpApp(tester, const MyApp());
      expect(find.text('Valeurs simulées en attente de connexion BLE'), findsOneWidget);
    });

    testWidgets('met à jour les barres de batterie après connexion BLE', (tester) async {
      await pumpApp(tester, const MyApp());
      BatteryService.instance.setBattery(percent: 65, name: 'Roller Test');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Valeurs simulées en attente de connexion BLE'), findsNothing);
      expect(find.textContaining('Roller Test'), findsOneWidget);
    });

    testWidgets('affiche la section Batterie', (tester) async {
      await pumpApp(tester, const MyApp());
      expect(find.text('Batterie'), findsOneWidget);
    });

    testWidgets('affiche Gauche et Droite pour les deux patins', (tester) async {
      await pumpApp(tester, const MyApp());
      expect(find.text('Gauche'), findsWidgets);
      expect(find.text('Droite'), findsWidgets);
    });
  });
}
