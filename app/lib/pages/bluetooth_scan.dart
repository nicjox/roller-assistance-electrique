import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_background.dart';
import '../services/battery_service.dart';

class BluetoothScanPage extends StatefulWidget {
  const BluetoothScanPage({super.key});

  @override
  State<BluetoothScanPage> createState() => _BluetoothScanPageState();
}

class _BluetoothScanPageState extends State<BluetoothScanPage> {
  final FlutterBluePlus flutterBlue = FlutterBluePlus();
  List<ScanResult> scanResults = [];
  bool isScanning = false;
  BluetoothDevice? connectedDevice;
  String searchFilter = '';
  final TextEditingController _searchController = TextEditingController();
  int? connectedBattery;
  bool isReadingBattery = false;

  @override
  void initState() {
    super.initState();
    _initBluetooth();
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
    // Android 12+ : BLUETOOTH_SCAN/CONNECT, plus localisation pour le scan BLE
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
        connectedBattery = null;
        isReadingBattery = true;
      });
      final level = await _fetchBatteryLevel(device);
      setState(() {
        connectedBattery = level;
        isReadingBattery = false;
      });
      BatteryService.instance.setBattery(
        percent: level,
        name: device.platformName.isNotEmpty ? device.platformName : device.remoteId.str,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connecté à ${device.platformName}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de connexion: $e')),
        );
      }
      setState(() {
        isReadingBattery = false;
      });
      BatteryService.instance.clear();
    }
  }

  Future<void> _disconnectDevice() async {
    if (connectedDevice != null) {
      try {
        await connectedDevice!.disconnect();
        setState(() {
          connectedDevice = null;
          connectedBattery = null;
          isReadingBattery = false;
        });
        BatteryService.instance.clear();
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

  Future<int?> _fetchBatteryLevel(BluetoothDevice device) async {
    try {
      final services = await device.discoverServices();
      for (final service in services) {
        // Standard Battery Service UUID 0x180F
        if (service.uuid.toString().toLowerCase() == '0000180f-0000-1000-8000-00805f9b34fb') {
          for (final characteristic in service.characteristics) {
            // Battery Level Characteristic UUID 0x2A19
            if (characteristic.uuid.toString().toLowerCase() == '00002a19-0000-1000-8000-00805f9b34fb') {
              final data = await characteristic.read();
              if (data.isNotEmpty) {
                return data.first; // pourcentage 0-100
              }
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lecture batterie impossible : $e')),
        );
      }
    }
    return null; // Non trouvé ou erreur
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
            // Section appareil connecté
            if (connectedDevice != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Appareil connecté',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(connectedDevice!.platformName),
                    const SizedBox(height: 8),
                    if (isReadingBattery)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Lecture de la batterie...'),
                          ],
                        ),
                      ),
                    if (!isReadingBattery && connectedBattery != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Batterie: $connectedBattery%',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      )
                    else if (!isReadingBattery && connectedBattery == null)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Batterie non exposée (service 0x180F absent)',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    const SizedBox(height: 4),
                    ElevatedButton(
                      onPressed: _disconnectDevice,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text(
                        'Déconnecter',
                        style: TextStyle(color: Colors.white),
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
            ElevatedButton.icon(
              onPressed: isScanning ? null : _startScan,
              icon: isScanning
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.bluetooth_searching),
              label: Text(isScanning ? 'Scan en cours...' : 'Démarrer le scan'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                backgroundColor: Colors.blue,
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
                        final signalStrength = _getSignalStrength(result.rssi);

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            title: Text(
                              device.platformName.isNotEmpty
                                  ? device.platformName
                                  : 'Appareil sans nom',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'ID: ${device.remoteId.str}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${result.rssi} dBm',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: signalStrength['color'] as Color,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: signalStrength['value'] as double,
                                              minHeight: 6,
                                              backgroundColor: Colors.grey[300],
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                signalStrength['color'] as Color,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            signalStrength['label'] as String,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: ElevatedButton(
                              onPressed: () => _connectToDevice(device),
                              child: const Text('Connecter'),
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
    _searchController.dispose();
    super.dispose();
  }

  List<ScanResult> _getFilteredResults() {
    // Filtrer par nom et trier par signal (le plus fort en premier)
    return scanResults
        .where((result) {
          final name = result.device.platformName.toLowerCase();
          return name.contains(searchFilter);
        })
        .toList()
        ..sort((a, b) => b.rssi.compareTo(a.rssi)); // Tri décroissant (meilleur signal en haut)
  }

  Map<String, dynamic> _getSignalStrength(int rssi) {
    // Interpréter la force du signal RSSI
    // RSSI : -30dBm (excellent) à -100dBm (très faible)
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
