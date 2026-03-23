import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/main.dart';
import 'package:app/services/battery_service.dart';

void main() {
  setUp(() {
    BatteryService.instance.clear();
  });

  group('MainNavigation - rendu initial', () {
    testWidgets('affiche le titre Smart roller dans l\'AppBar', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Smart roller'), findsOneWidget);
    });

    testWidgets('affiche "Déconnecté" quand BLE non connecté', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Déconnecté'), findsOneWidget);
    });

    testWidgets('affiche "Connecté" quand BatteryService a un level', (tester) async {
      BatteryService.instance.setBattery(percent: 80, name: 'Roller G');

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Connecté'), findsOneWidget);
    });

    testWidgets('l\'icône Bluetooth est présente dans l\'AppBar', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bluetooth), findsOneWidget);
    });
  });

  group('MainNavigation - navigation par onglets', () {
    testWidgets('tap sur "Trajet" affiche la TrajetPage', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trajet'));
      await tester.pumpAndSettle();

      // TrajetPage contient ce texte
      expect(find.text('Itinéraire'), findsOneWidget);
    });

    testWidgets('tap sur "Entretien" affiche la EntretienPage', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Entretien'));
      await tester.pumpAndSettle();

      expect(find.text('Entretien'), findsWidgets);
    });

    testWidgets('tap sur "Dashboard" revient à la StatPage', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trajet'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsOneWidget);
    });
  });

  group('MainNavigation - bouton retour', () {
    testWidgets('bouton retour revient à la page précédente', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Naviguer vers Trajet
      await tester.tap(find.text('Trajet'));
      await tester.pumpAndSettle();

      // Appuyer sur retour
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Doit être revenu au Dashboard
      expect(find.byIcon(Icons.speed_outlined), findsOneWidget);
    });
  });

  group('MainNavigation - accès Bluetooth', () {
    testWidgets('tap sur icône Bluetooth ouvre la BluetoothScanPage', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bluetooth));
      await tester.pumpAndSettle();

      expect(find.text('Appareillage Bluetooth'), findsOneWidget);
    });
  });

  group('StatPage - batterie', () {
    testWidgets('affiche le texte valeurs simulées quand non connecté', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(
        find.text('Valeurs simulées en attente de connexion BLE'),
        findsOneWidget,
      );
    });

    testWidgets('met à jour les barres de batterie après connexion BLE', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      BatteryService.instance.setBattery(percent: 65, name: 'Roller Test');
      await tester.pumpAndSettle();

      // Le texte "valeurs simulées" ne doit plus apparaître
      expect(
        find.text('Valeurs simulées en attente de connexion BLE'),
        findsNothing,
      );
      // Le nom de l'appareil doit apparaître
      expect(find.textContaining('Roller Test'), findsOneWidget);
    });

    testWidgets('affiche la section Batterie', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Batterie'), findsOneWidget);
    });

    testWidgets('affiche Gauche et Droite pour les deux patins', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Gauche'), findsWidgets);
      expect(find.text('Droite'), findsWidgets);
    });
  });
}
