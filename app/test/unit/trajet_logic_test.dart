import 'package:flutter_test/flutter_test.dart';

// Logique extraite de _TrajetPageState pour être testable unitairement.
// Recommandation : déplacer ces calculs dans un TrajetService injectable.

const double batteryConsumptionPerKm = 1.0;

double estimateBatteryUsage(double distanceKm) {
  return distanceKm * batteryConsumptionPerKm;
}

double remainingBattery(int currentLevel, double usage) {
  return (currentLevel - usage).clamp(0.0, 100.0);
}

bool isLowBattery(double remaining) {
  return remaining <= 20.0;
}

String? validateRouteInputs({
  required String origin,
  required String destination,
  required String apiKey,
}) {
  if (origin.isEmpty || destination.isEmpty) {
    return 'Veuillez remplir les deux champs';
  }
  if (apiKey.isEmpty) {
    return 'Clé Google Maps manquante. Lancez l\'app avec --dart-define=GOOGLE_MAPS_API_KEY=...';
  }
  return null;
}

void main() {
  group('estimateBatteryUsage()', () {
    test('5 km → 5% de consommation', () {
      expect(estimateBatteryUsage(5.0), equals(5.0));
    });

    test('0 km → 0% de consommation', () {
      expect(estimateBatteryUsage(0.0), equals(0.0));
    });

    test('12.3 km → 12.3% de consommation', () {
      expect(estimateBatteryUsage(12.3), closeTo(12.3, 0.001));
    });

    test('100 km → 100% (trajet entier)', () {
      expect(estimateBatteryUsage(100.0), equals(100.0));
    });
  });

  group('remainingBattery()', () {
    test('81% - 10% usage → 71.0%', () {
      expect(remainingBattery(81, 10.0), equals(71.0));
    });

    test('résultat clampé à 0 si usage dépasse le niveau', () {
      expect(remainingBattery(20, 30.0), equals(0.0));
    });

    test('résultat clampé à 100 si usage est négatif (cas anormal)', () {
      expect(remainingBattery(100, -5.0), equals(100.0));
    });

    test('batterie exactement à 0 quand usage == level', () {
      expect(remainingBattery(50, 50.0), equals(0.0));
    });

    test('batterie à 76% - usage 5.2% → 70.8%', () {
      expect(remainingBattery(76, 5.2), closeTo(70.8, 0.001));
    });
  });

  group('isLowBattery()', () {
    test('20% → alerte batterie faible (limite)', () {
      expect(isLowBattery(20.0), isTrue);
    });

    test('21% → pas d\'alerte', () {
      expect(isLowBattery(21.0), isFalse);
    });

    test('0% → alerte', () {
      expect(isLowBattery(0.0), isTrue);
    });

    test('100% → pas d\'alerte', () {
      expect(isLowBattery(100.0), isFalse);
    });
  });

  group('validateRouteInputs()', () {
    test('origine vide → erreur champs', () {
      final error = validateRouteInputs(
        origin: '',
        destination: 'Paris',
        apiKey: 'key123',
      );
      expect(error, equals('Veuillez remplir les deux champs'));
    });

    test('destination vide → erreur champs', () {
      final error = validateRouteInputs(
        origin: 'Lyon',
        destination: '',
        apiKey: 'key123',
      );
      expect(error, equals('Veuillez remplir les deux champs'));
    });

    test('les deux champs vides → erreur champs', () {
      final error = validateRouteInputs(
        origin: '',
        destination: '',
        apiKey: 'key123',
      );
      expect(error, contains('remplir'));
    });

    test('clé API vide → erreur clé manquante', () {
      final error = validateRouteInputs(
        origin: 'Lyon',
        destination: 'Paris',
        apiKey: '',
      );
      expect(error, contains('Google Maps'));
    });

    test('tout valide → null (pas d\'erreur)', () {
      final error = validateRouteInputs(
        origin: 'Lyon',
        destination: 'Paris',
        apiKey: 'key123',
      );
      expect(error, isNull);
    });
  });
}
