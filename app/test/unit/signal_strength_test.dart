import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Copie extraite de BluetoothScanPage pour permettre le test unitaire pur.
// Quand _getSignalStrength sera extraite dans un service/helper, importer
// directement depuis ce service.
Map<String, dynamic> getSignalStrength(int rssi) {
  if (rssi >= -50) {
    return {'value': 1.0, 'color': Colors.green, 'label': 'Excellent (très proche)'};
  } else if (rssi >= -70) {
    return {'value': 0.75, 'color': Colors.lime, 'label': 'Bon (proche)'};
  } else if (rssi >= -85) {
    return {'value': 0.5, 'color': Colors.yellow, 'label': 'Acceptable (moyen)'};
  } else if (rssi >= -100) {
    return {'value': 0.25, 'color': Colors.orange, 'label': 'Faible (loin)'};
  } else {
    return {'value': 0.1, 'color': Colors.red, 'label': 'Très faible'};
  }
}

void main() {
  group('getSignalStrength() - paliers RSSI', () {
    test('-49 dBm → Excellent', () {
      final result = getSignalStrength(-49);
      expect(result['label'], contains('Excellent'));
      expect(result['value'], equals(1.0));
      expect(result['color'], equals(Colors.green));
    });

    test('-50 dBm → Excellent (limite basse incluse)', () {
      final result = getSignalStrength(-50);
      expect(result['label'], contains('Excellent'));
    });

    test('-51 dBm → Bon', () {
      final result = getSignalStrength(-51);
      expect(result['label'], contains('Bon'));
      expect(result['value'], equals(0.75));
    });

    test('-70 dBm → Bon (limite basse incluse)', () {
      final result = getSignalStrength(-70);
      expect(result['label'], contains('Bon'));
    });

    test('-71 dBm → Acceptable', () {
      final result = getSignalStrength(-71);
      expect(result['label'], contains('Acceptable'));
      expect(result['value'], equals(0.5));
    });

    test('-85 dBm → Acceptable (limite basse incluse)', () {
      final result = getSignalStrength(-85);
      expect(result['label'], contains('Acceptable'));
    });

    test('-86 dBm → Faible', () {
      final result = getSignalStrength(-86);
      expect(result['label'], contains('Faible'));
      expect(result['value'], equals(0.25));
      expect(result['color'], equals(Colors.orange));
    });

    test('-100 dBm → Faible (limite basse incluse)', () {
      final result = getSignalStrength(-100);
      expect(result['label'], contains('Faible'));
    });

    test('-101 dBm → Très faible', () {
      final result = getSignalStrength(-101);
      expect(result['label'], equals('Très faible'));
      expect(result['value'], equals(0.1));
      expect(result['color'], equals(Colors.red));
    });

    test('-120 dBm → Très faible (signal extrême)', () {
      final result = getSignalStrength(-120);
      expect(result['label'], equals('Très faible'));
    });
  });

  group('getSignalStrength() - invariants', () {
    final rssiValues = [-49, -50, -70, -85, -100, -101, -120];

    test('value est toujours dans [0.0, 1.0]', () {
      for (final rssi in rssiValues) {
        final result = getSignalStrength(rssi);
        final v = result['value'] as double;
        expect(v, inInclusiveRange(0.0, 1.0),
            reason: 'value hors bornes pour rssi=$rssi');
      }
    });

    test('label est toujours une chaîne non vide', () {
      for (final rssi in rssiValues) {
        final result = getSignalStrength(rssi);
        expect((result['label'] as String).isNotEmpty, isTrue);
      }
    });

    test('color est toujours non null', () {
      for (final rssi in rssiValues) {
        expect(getSignalStrength(rssi)['color'], isNotNull);
      }
    });

    test('valeur décroît quand le signal empire', () {
      final excellent = getSignalStrength(-49)['value'] as double;
      final bon = getSignalStrength(-60)['value'] as double;
      final acceptable = getSignalStrength(-80)['value'] as double;
      final faible = getSignalStrength(-90)['value'] as double;
      final tresFaible = getSignalStrength(-110)['value'] as double;

      expect(excellent, greaterThan(bon));
      expect(bon, greaterThan(acceptable));
      expect(acceptable, greaterThan(faible));
      expect(faible, greaterThan(tresFaible));
    });
  });
}
