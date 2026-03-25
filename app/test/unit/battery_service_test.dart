import 'package:flutter_test/flutter_test.dart';
import 'package:app/services/battery_service.dart';

void main() {
  // Réinitialise le service avant chaque test
  setUp(() {
    BatteryService.instance.clear();
  });

  group('BatteryService - setBattery()', () {
    test('met à jour level et deviceName avec des valeurs valides', () {
      BatteryService.instance.setBattery(percent: 75, name: 'Roller G');

      expect(BatteryService.instance.level.value, equals(75));
      expect(BatteryService.instance.deviceName.value, equals('Roller G'));
    });

    test('accepte level = 0 (batterie vide)', () {
      BatteryService.instance.setBattery(percent: 0, name: 'Test');

      expect(BatteryService.instance.level.value, equals(0));
    });

    test('accepte level = 100 (batterie pleine)', () {
      BatteryService.instance.setBattery(percent: 100, name: 'Test');

      expect(BatteryService.instance.level.value, equals(100));
    });

    test('accepte percent = null (pas de donnée BLE)', () {
      BatteryService.instance.setBattery(percent: null);

      expect(BatteryService.instance.level.value, isNull);
    });

    test('accepte name = null', () {
      BatteryService.instance.setBattery(percent: 50, name: null);

      expect(BatteryService.instance.deviceName.value, isNull);
    });

    test('écrase une valeur précédente', () {
      BatteryService.instance.setBattery(percent: 80, name: 'Ancien');
      BatteryService.instance.setBattery(percent: 42, name: 'Nouveau');

      expect(BatteryService.instance.level.value, equals(42));
      expect(BatteryService.instance.deviceName.value, equals('Nouveau'));
    });
  });

  group('BatteryService - clear()', () {
    test('remet level et deviceName à null', () {
      BatteryService.instance.setBattery(percent: 65, name: 'Roller D');
      BatteryService.instance.clear();

      expect(BatteryService.instance.level.value, isNull);
      expect(BatteryService.instance.deviceName.value, isNull);
    });

    test('clear() sur un service déjà vide ne lève pas d\'exception', () {
      expect(() => BatteryService.instance.clear(), returnsNormally);
    });
  });

  group('BatteryService - réactivité ValueNotifier', () {
    test('level notifie les listeners lors d\'un setBattery()', () {
      int notifyCount = 0;
      BatteryService.instance.level.addListener(() => notifyCount++);

      BatteryService.instance.setBattery(percent: 55);

      expect(notifyCount, greaterThanOrEqualTo(1));
      BatteryService.instance.level.removeListener(() {});
    });

    test('deviceName notifie les listeners lors d\'un setBattery()', () {
      int notifyCount = 0;
      BatteryService.instance.deviceName.addListener(() => notifyCount++);

      BatteryService.instance.setBattery(percent: 55, name: 'Test');

      expect(notifyCount, greaterThanOrEqualTo(1));
    });

    test('level notifie les listeners lors d\'un clear()', () {
      BatteryService.instance.setBattery(percent: 55);

      int notifyCount = 0;
      BatteryService.instance.level.addListener(() => notifyCount++);
      BatteryService.instance.clear();

      expect(notifyCount, greaterThanOrEqualTo(1));
    });
  });

  group('BatteryService - singleton', () {
    test('deux accès à instance retournent le même objet', () {
      expect(
        identical(BatteryService.instance, BatteryService.instance),
        isTrue,
      );
    });
  });
}
