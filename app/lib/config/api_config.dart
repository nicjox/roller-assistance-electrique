/// Configuration API pour l'application Roller Assistance Électrique
class ApiConfig {
  /// Clé API Google Maps injectée au build avec:
  /// flutter run --dart-define=GOOGLE_MAPS_API_KEY=votre_cle
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );
}
