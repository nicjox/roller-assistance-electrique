import 'package:flutter/material.dart';
import 'dart:ui';
import 'pages/stat.dart';
import 'pages/trajet.dart';
import 'pages/entretien.dart';
import 'pages/tutoriels.dart';
import 'pages/sav.dart';
import 'pages/bluetooth_scan.dart';
import 'services/battery_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      title: 'Smart roller',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const MainNavigation(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _indexPage = 0;
  int _lastPage = 0;

  final List<Widget> _pages = const [
    StatPage(),
    TrajetPage(),
    EntretienPage(),
    TutorielsPage(),
    SavPage(),
  ];

  void _onBottomTap(int index) {
    setState(() {
      _lastPage = _indexPage;
      _indexPage = index;
    });
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      extendBody: true,
      //ruban haut
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 16, 23, 44),
        surfaceTintColor: Colors.white,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: ValueListenableBuilder<bool>(
          valueListenable: BatteryService.instance.isConnected,
          builder: (context, isConnected, _) {
            final statusText = isConnected ? 'Connecté' : 'Déconnecté';
            final statusColor = isConnected ? Colors.greenAccent.shade400 : Colors.redAccent.shade400;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Smart roller', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  statusText,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ],
            );
          },
        ),
        actionsIconTheme: const IconThemeData(color: Colors.white, size: 22),
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth),
            tooltip: 'Bluetooth',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BluetoothScanPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.support_agent),
            tooltip: 'SAV',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SavPage()),
              );
            },
          ),
        ],
        leading:  IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Retour',
          onPressed: () {
            if (_indexPage != _lastPage){
              setState(() {
                _indexPage = _lastPage;
              });
            }
          },
        ),
      ),

      body: IndexedStack(
        index: _indexPage,
        children: _pages,
      ),

      //ruban bas
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
                ),
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  currentIndex: _indexPage,
                  onTap: _onBottomTap,
                  elevation: 0,
                  iconSize: 21,
                  selectedFontSize: 11,
                  unselectedFontSize: 11,
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white70,
                  backgroundColor: Colors.transparent,
                  items: const [
                    BottomNavigationBarItem(icon: Icon(Icons.speed_outlined), label: 'Dashboard'),
                    //BottomNavigationBarItem(icon: Icon(Icons.control_camera_outlined), label: 'Commandes'),
                    BottomNavigationBarItem(icon: Icon(Icons.route_outlined), label: 'Trajet'),
                    BottomNavigationBarItem(icon: Icon(Icons.home_repair_service_outlined), label: 'Entretien'),
                    BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Apprentissage'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
