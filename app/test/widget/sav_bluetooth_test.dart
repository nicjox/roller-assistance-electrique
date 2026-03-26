import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/pages/sav.dart';
import 'package:app/pages/bluetooth_scan.dart';

// ──────────────────────────────────────────
// Helper : wrap un widget dans un MaterialApp minimal
// ──────────────────────────────────────────
Widget wrapWithApp(Widget child) {
  return MaterialApp(
    home: child,
  );
}

void main() {
  // ══════════════════════════════════════════
  // SavPage
  // ══════════════════════════════════════════
  group('SavPage - rendu', () {
    testWidgets('affiche le titre "Support & Contact"', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('Support & Contact'), findsOneWidget);
    });

    testWidgets('affiche le nom de l\'équipe', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('Équipe Théière 418'), findsOneWidget);
    });

    testWidgets('affiche l\'email de contact', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('support@theiere418.com'), findsOneWidget);
    });

    testWidgets('affiche le numéro de téléphone', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('+33 1 23 45 67 89'), findsOneWidget);
    });

    testWidgets('affiche les horaires', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('Lun-Ven: 9h-18h'), findsOneWidget);
    });

    testWidgets('affiche le bouton "Contacter le support"', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('Contacter le support'), findsOneWidget);
    });
  });

  group('SavPage - FAQ', () {
    testWidgets('affiche la section "Questions Fréquentes"', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('Questions Fréquentes'), findsOneWidget);
    });

    testWidgets('affiche les 3 questions FAQ', (tester) async {
      await tester.pumpWidget(wrapWithApp(const SavPage()));
      await tester.pumpAndSettle();

      expect(find.text('Problème de connexion'), findsOneWidget);
      expect(find.text('Batterie qui se décharge vite'), findsOneWidget);
      expect(find.text('Données non synchronisées'), findsOneWidget);
    });
  });

  group('SavPage - navigation', () {
    testWidgets('bouton retour pop la page', (tester) async {
      // On pousse SavPage par-dessus une page de base pour tester le pop
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) {
          return ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavPage()),
            ),
            child: const Text('Ouvrir SAV'),
          );
        }),
      ));

      await tester.tap(find.text('Ouvrir SAV'));
      await tester.pumpAndSettle();

      expect(find.text('Support & Contact'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Ouvrir SAV'), findsOneWidget);
    });
  });

  // ══════════════════════════════════════════
  // BluetoothScanPage
  // ══════════════════════════════════════════
  group('BluetoothScanPage - état initial', () {
    testWidgets('affiche le titre "Appareillage Bluetooth"', (tester) async {
      await tester.pumpWidget(wrapWithApp(const BluetoothScanPage()));
      await tester.pumpAndSettle();

      expect(find.text('Appareillage Bluetooth'), findsOneWidget);
    });

    testWidgets('affiche "Aucun appareil connecté" au démarrage', (tester) async {
      await tester.pumpWidget(wrapWithApp(const BluetoothScanPage()));
      await tester.pumpAndSettle();

      expect(find.text('Aucun appareil connecté'), findsOneWidget);
    });

    testWidgets('le bouton "Démarrer le scan" est présent et actif', (tester) async {
      await tester.pumpWidget(wrapWithApp(const BluetoothScanPage()));
      await tester.pumpAndSettle();

      final button = find.widgetWithText(ElevatedButton, 'Démarrer le scan');
      expect(button, findsOneWidget);

      final widget = tester.widget<ElevatedButton>(button);
      expect(widget.onPressed, isNotNull); // bouton actif
    });

    testWidgets('affiche le champ de filtre par nom', (tester) async {
      await tester.pumpWidget(wrapWithApp(const BluetoothScanPage()));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.widgetWithIcon(TextField, Icons.search), findsOneWidget);
    });

    testWidgets('"Appareils disponibles" est affiché', (tester) async {
      await tester.pumpWidget(wrapWithApp(const BluetoothScanPage()));
      await tester.pumpAndSettle();

      expect(find.text('Appareils disponibles'), findsOneWidget);
    });
  });

  group('BluetoothScanPage - filtre de recherche', () {
    testWidgets('saisir du texte affiche l\'icône clear', (tester) async {
      await tester.pumpWidget(wrapWithApp(const BluetoothScanPage()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'roller');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.clear), findsOneWidget);
    });

    testWidgets('taper sur clear vide le champ', (tester) async {
      await tester.pumpWidget(wrapWithApp(const BluetoothScanPage()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'roller');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(find.byType(TextField));
      expect(tf.controller?.text, isEmpty);
      expect(find.byIcon(Icons.clear), findsNothing);
    });
  });
}
