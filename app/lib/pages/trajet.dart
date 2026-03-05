import 'dart:ui';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../config/app_background.dart';
import '../config/api_config.dart';

class FrostedGlassCard extends StatelessWidget {
  final Widget? child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry padding;
  final double backgroundOpacity;

  const FrostedGlassCard({
    super.key,
    this.child,
    this.borderRadius = 25.0,
    this.blurSigma = 70.0,
    this.padding = const EdgeInsets.all(16.0),
    this.backgroundOpacity = 0.3,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(
              135,
              47,
              56,
              78,
            ).withValues(alpha: backgroundOpacity),
            border: Border.all(
              color: const Color.fromARGB(
                255,
                107,
                106,
                119,
              ).withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: padding,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class TrajetPage extends StatefulWidget {
  const TrajetPage({super.key});

  @override
  State<TrajetPage> createState() => _TrajetPageState();
}

class _TrajetPageState extends State<TrajetPage> {
  var leftBattery = 81;
  var rightBattery = 76;
  var distance = 0.0;
  var status = false;

  // Nouveaux champs pour le trajet
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  bool _isLoading = false;
  bool _isLocatingPosition = false;
  bool _originUsesCurrentLocation = false;
  String? _originCoordinates;
  String? _errorMessage;
  String? _mapUrl;
  double _estimatedBatteryUsage = 0.0;
  String? _duration;

  // Consommation estimée : 1% de batterie par km (moyenne des deux batteries)
  static const double batteryConsumptionPerKm = 1.0;

  @override
  void initState() {
    super.initState();
    status = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _useCurrentLocationAsOrigin(showErrors: false, force: false);
    });
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _calculateRoute() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _mapUrl = null;
      distance = 0.0;
      _estimatedBatteryUsage = 0.0;
      _duration = null;
    });

    final originInput = _originController.text.trim();
    final origin = _originUsesCurrentLocation && _originCoordinates != null
        ? _originCoordinates!
        : originInput;
    final destination = _destinationController.text.trim();

    if (originInput.isEmpty || destination.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez remplir les deux champs';
        _isLoading = false;
      });
      return;
    }

    const apiKey = ApiConfig.googleMapsApiKey;
    if (apiKey.isEmpty) {
      setState(() {
        _errorMessage =
            'Clé Google Maps manquante. Lancez l\'app avec --dart-define=GOOGLE_MAPS_API_KEY=...';
        _isLoading = false;
      });
      return;
    }

    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=${Uri.encodeComponent(origin)}&'
        'destination=${Uri.encodeComponent(destination)}&'
        'mode=walking&'
        'key=$apiKey',
      );

      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception(
                'Délai de connexion dépassé. Vérifiez votre connexion internet.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final leg = route['legs'][0];

          // Distance en mètres, convertir en km
          final distanceInMeters = leg['distance']['value'];
          final distanceInKm = distanceInMeters / 1000.0;

          // Durée du trajet
          final durationText = leg['duration']['text'];

          // Calculer l'estimation de batterie
          final batteryUsage = distanceInKm * batteryConsumptionPerKm;

          // Créer l'URL de la carte statique
          final startLat = leg['start_location']['lat'];
          final startLng = leg['start_location']['lng'];
          final endLat = leg['end_location']['lat'];
          final endLng = leg['end_location']['lng'];

          final mapStaticUrl =
              'https://maps.googleapis.com/maps/api/staticmap?'
              'size=600x400&'
              'markers=color:green|label:A|$startLat,$startLng&'
              'markers=color:red|label:B|$endLat,$endLng&'
              'path=color:0x0000ff|weight:5|enc:${route['overview_polyline']['points']}&'
              'key=$apiKey';

          setState(() {
            distance = distanceInKm;
            _estimatedBatteryUsage = batteryUsage;
            _duration = durationText;
            _mapUrl = mapStaticUrl;
            _isLoading = false;
          });
        } else {
          final errorStatus = data['status'];
          String errorMessage =
              'Impossible de calculer l\'itinéraire : $errorStatus';

          // Messages d'erreur plus explicites
          if (errorStatus == 'REQUEST_DENIED') {
            errorMessage =
                'API refusée. Vérifiez que :\n'
                '1. L\'API Directions est activée sur Google Cloud\n'
                '2. La clé API est correcte\n'
                '3. Les restrictions de la clé sont configurées';
          } else if (errorStatus == 'ZERO_RESULTS') {
            errorMessage = 'Aucun itinéraire trouvé entre ces deux points';
          } else if (errorStatus == 'OVER_QUERY_LIMIT') {
            errorMessage = 'Limite de requêtes dépassée';
          } else if (errorStatus == 'INVALID_REQUEST') {
            errorMessage = 'Requête invalide. Vérifiez les adresses saisies';
          }

          setState(() {
            _errorMessage = errorMessage;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage =
              'Erreur serveur (${response.statusCode})\n${response.body}';
          _isLoading = false;
        });
      }
    } catch (e) {
      String errorMsg = 'Erreur : ${e.toString()}';

      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed to fetch')) {
        errorMsg =
            'Erreur de connexion :\n'
            '1. Vérifiez votre connexion internet\n'
            '2. Vérifiez que l\'émulateur a accès à internet\n'
            '3. Désactivez les proxys/VPN si nécessaire';
      } else if (e.toString().contains('Délai')) {
        errorMsg =
            'Temps de connexion dépassé.\nVérifiez votre connexion internet.';
      }

      setState(() {
        _errorMessage = errorMsg;
        _isLoading = false;
      });
    }
  }

  Future<void> _useCurrentLocationAsOrigin({
    bool showErrors = true,
    bool force = true,
  }) async {
    if (!force && _originController.text.trim().isNotEmpty) {
      return;
    }

    setState(() {
      _isLocatingPosition = true;
      if (showErrors) {
        _errorMessage = null;
      }
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          if (showErrors) {
            _errorMessage =
                'La localisation est désactivée. Activez le GPS pour utiliser votre position actuelle.';
          }
          _isLocatingPosition = false;
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          if (showErrors) {
            _errorMessage =
                'Permission de localisation refusée. Autorisez-la dans les réglages.';
          }
          _isLocatingPosition = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final origin = '${position.latitude},${position.longitude}';
      setState(() {
        _originCoordinates = origin;
        _originUsesCurrentLocation = true;
        _originController.text = 'Ma position';
        _isLocatingPosition = false;
      });
    } catch (e) {
      setState(() {
        if (showErrors) {
          _errorMessage = 'Impossible de récupérer votre position actuelle: $e';
        }
        _isLocatingPosition = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppGradientBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Formulaire de saisie du trajet
            FrostedGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Planifier un trajet',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _originController,
                    onChanged: (value) {
                      if (value.trim() != 'Ma position' &&
                          _originUsesCurrentLocation) {
                        setState(() {
                          _originUsesCurrentLocation = false;
                          _originCoordinates = null;
                        });
                      }
                    },
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Départ',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(
                        Icons.my_location,
                        color: Colors.white70,
                      ),
                      suffixIcon: _isLocatingPosition
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : IconButton(
                              tooltip: 'Utiliser la position actuelle',
                              onPressed: () => _useCurrentLocationAsOrigin(
                                showErrors: true,
                                force: true,
                              ),
                              icon: const Icon(
                                Icons.gps_fixed,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _destinationController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Destination',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(
                        Icons.location_on,
                        color: Colors.white70,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _calculateRoute,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Calculer l\'itinéraire',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Affichage des résultats
            if (distance > 0) ...[
              const SizedBox(height: 16),

              // Carte
              if (_mapUrl != null)
                FrostedGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Itinéraire',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _mapUrl!,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 250,
                              alignment: Alignment.center,
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 250,
                              alignment: Alignment.center,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red,
                                    size: 48,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Erreur de chargement de la carte',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Informations du trajet
              FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Détails du trajet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Distance
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.straighten,
                                color: Colors.blue,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Distance',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${distance.toStringAsFixed(2)} km',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 16),

                    // Durée
                    if (_duration != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.access_time,
                                  color: Colors.orange,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Durée estimée',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            _duration!,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                    if (_duration != null) ...[
                      const SizedBox(height: 16),
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 16),
                    ],

                    // Estimation batterie
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.battery_charging_full,
                                color: Colors.green,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Batterie utilisée',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '~${_estimatedBatteryUsage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Batterie restante après le trajet
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Batterie gauche après trajet',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${(leftBattery - _estimatedBatteryUsage).clamp(0, 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color:
                                      (leftBattery - _estimatedBatteryUsage) >
                                          20
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Batterie droite après trajet',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${(rightBattery - _estimatedBatteryUsage).clamp(0, 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color:
                                      (rightBattery - _estimatedBatteryUsage) >
                                          20
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // État actuel des batteries
              FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'État actuel des batteries',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Gauche',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '$leftBattery%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: leftBattery / 100,
                      backgroundColor: Colors.white24,
                      color: Colors.lightGreenAccent,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Droite',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '$rightBattery%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: rightBattery / 100,
                      backgroundColor: Colors.white24,
                      color: Colors.lightGreenAccent,
                      minHeight: 8,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
