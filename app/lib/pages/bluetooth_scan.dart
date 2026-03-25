import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_background.dart';
import '../services/battery_service.dart';
import '../services/gyro_service.dart';

class BluetoothScanPage extends StatefulWidget {
  const BluetoothScanPage({super.key});

  @override
  State<BluetoothScanPage> createState() => _BluetoothScanPageState();
}

class _BluetoothScanPageState extends State<BluetoothScanPage> {
  final FlutterBluePlus flutterBlue = FlutterBluePlus();
  static const String _friendlyDeviceName = 'Smart rollers';

  List<ScanResult> scanResults = [];
  bool isScanning = false;
  BluetoothDevice? connectedDevice;
  String searchFilter = '';
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<BluetoothConnectionState>? _connectionStateSubscription;

  @override
  void initState() {
    super.initState();
    _initBluetooth();
    _restoreExistingConnection();
  }

  Future<void> _restoreExistingConnection() async {
    final device = GyroService.instance.connectedDevice;
    if (device == null) {
      return;
    }

    final state = await device.connectionState.first;
    if (state != BluetoothConnectionState.connected) {
      BatteryService.instance.clear();
      GyroService.instance.clear();
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      connectedDevice = device;
    });
    BatteryService.instance.setConnected(
      name: _friendlyDeviceName,
    );
    _watchConnection(device);
  }

  Future<void> _initBluetooth() async {
    // Vérifier si Bluetooth est disponible
    try {
      bool isSupported = await FlutterBluePlus.isSupported;
      if (!isSupported) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bluetooth n\'est pas supporté sur cet appareil')),
          );
        }
      }
      // Demander les permissions au démarrage
      await _ensurePermissions();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  Future<bool> _ensurePermissions() async {
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    final allGranted = statuses.values.every((status) => status.isGranted);

    if (!allGranted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permissions Bluetooth/Localisation refusées. Autorisez-les dans les réglages.'),
        ),
      );
    }

    return allGranted;
  }

  Future<void> _startScan() async {
    try {
      // Vérifier permissions avant de scanner
      final granted = await _ensurePermissions();
      if (!granted) return;

      // Vérifier que le Bluetooth est allumé
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Activez le Bluetooth pour lancer le scan.')),
          );
        }
        return;
      }

      setState(() {
        isScanning = true;
        scanResults.clear();
      });

      // Arrêter tout scan précédent
      await FlutterBluePlus.stopScan();

      // Démarrer le scan avec un timeout de 10 secondes
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 10),
        androidScanMode: AndroidScanMode.lowLatency,
      );

      // Écouter les résultats du scan
      FlutterBluePlus.scanResults.listen(
        (results) {
          setState(() {
            scanResults = results;
          });
        },
      );

      // Arrêter le scanning après 10 secondes
      await Future.delayed(const Duration(seconds: 10));
      await FlutterBluePlus.stopScan();

      setState(() {
        isScanning = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du scan: $e')),
        );
      }
      setState(() {
        isScanning = false;
      });
    }
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      setState(() {
        connectedDevice = device;
      });
      BatteryService.instance.setConnected(
        name: _friendlyDeviceName,
      );
      _watchConnection(device);
      final gyroReady = await GyroService.instance.startForDevice(device);
      if (!gyroReady && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Caracteristique gyroscope introuvable sur cet appareil BLE.')),
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connecté à Smart rollers')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de connexion: $e')),
        );
      }
      setState(() {
        connectedDevice = null;
      });
      await GyroService.instance.stop();
      BatteryService.instance.clear();
      GyroService.instance.clear();
    }
  }

  void _watchConnection(BluetoothDevice device) {
    _connectionStateSubscription?.cancel();
    _connectionStateSubscription = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        if (mounted) {
          setState(() {
            connectedDevice = null;
          });
        }
        BatteryService.instance.clear();
        GyroService.instance.clear();
      }
    });
  }

  Future<void> _disconnectDevice() async {
    if (connectedDevice != null) {
      try {
        await connectedDevice!.disconnect();
        setState(() {
          connectedDevice = null;
        });
        await _connectionStateSubscription?.cancel();
        _connectionStateSubscription = null;
        await GyroService.instance.stop();
        BatteryService.instance.clear();
        GyroService.instance.clear();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Déconnecté')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur de déconnexion: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 16, 23, 44),
        foregroundColor: Colors.white,
        title: const Text('Appareillage Bluetooth'),
        centerTitle: true,
      ),
      body: AppGradientBackground(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
            if (connectedDevice != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.lightGreenAccent, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Appareil connecté',
                          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      _friendlyDeviceName,
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                      onPressed: _disconnectDevice,
                      icon: const Icon(Icons.link_off, size: 18),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.65)),
                        backgroundColor: Colors.red.withValues(alpha: 0.08),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      label: const Text(
                        'Déconnecter',
                      ),
                    ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Aucun appareil connecté',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            const SizedBox(height: 24),
            // Bouton de scan
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: isScanning ? null : _startScan,
                    icon: isScanning
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.bluetooth_searching),
                    label: Text(isScanning ? 'Scan en cours...' : 'Démarrer le scan'),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.transparent,
                      disabledForegroundColor: Colors.white70,
                      disabledBackgroundColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Liste des appareils trouvés
            const Text(
              'Appareils disponibles',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            // Champ de recherche
            TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  searchFilter = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Filtrer par nom...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchFilter.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            searchFilter = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: scanResults.isEmpty
                  ? Center(
                      child: Text(
                        isScanning
                            ? 'Scan en cours...'
                            : 'Aucun appareil trouvé. Appuyez sur "Démarrer le scan"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _getFilteredResults().length,
                      itemBuilder: (context, index) {
                        final result = _getFilteredResults()[index];
                        final device = result.device;

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                                ),
                                child: ListTile(
                                  title: Text(
                                    _friendlyDeviceName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Prêt à connecter',
                                    style: TextStyle(fontSize: 12, color: Colors.white70),
                                  ),
                                  trailing: OutlinedButton(
                                    onPressed: () => _connectToDevice(device),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    child: const Text('Connecter'),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    _connectionStateSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<ScanResult> _getFilteredResults() {
    // Filtrer par nom et trier par signal (le plus fort en premier)
    return scanResults
        .where((result) {
          final rawName = result.device.platformName.trim();
          if (rawName.isEmpty) {
            return false;
          }

          final name = rawName.toLowerCase();
          if (!name.contains('esp32')) {
            return false;
          }

          if (searchFilter.isEmpty) {
            return true;
          }

          return name.contains(searchFilter);
        })
        .toList()
        ..sort((a, b) => b.rssi.compareTo(a.rssi)); // Tri décroissant (meilleur signal en haut)
  }

  Map<String, dynamic> _getSignalStrength(int rssi) {
    // Interpréter la force du signal
    if (rssi >= -50) {
      return {
        'value': 1.0,
        'color': Colors.green,
        'label': 'Excellent (très proche)',
      };
    } else if (rssi >= -70) {
      return {
        'value': 0.75,
        'color': Colors.lime,
        'label': 'Bon (proche)',
      };
    } else if (rssi >= -85) {
      return {
        'value': 0.5,
        'color': Colors.yellow,
        'label': 'Acceptable (moyen)',
      };
    } else if (rssi >= -100) {
      return {
        'value': 0.25,
        'color': Colors.orange,
        'label': 'Faible (loin)',
      };
    } else {
      return {
        'value': 0.1,
        'color': Colors.red,
        'label': 'Très faible',
      };
    }
  }
}
