/// Configuration API
class ApiConfig {
  /// flutter run --dart-define=GOOGLE_MAPS_API_KEY=la_clé
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );
}
