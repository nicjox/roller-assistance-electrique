import 'package:flutter/material.dart';
import 'pages/stat.dart';
//import 'pages/controle.dart';
import 'pages/trajet.dart';
import 'pages/entretien.dart';
import 'pages/tutoriels.dart';
import 'pages/sav.dart';
import 'pages/bluetooth_scan.dart';
import 'services/battery_service.dart';
//import 'package:http/http.dart' as http;
//import 'dart:convert';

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
    //ControlePage(),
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
        title: ValueListenableBuilder<int?>(
          valueListenable: BatteryService.instance.level,
          builder: (context, level, _) {
            final isConnected = level != null;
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
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _indexPage,
              onTap: _onBottomTap,
              elevation: 0,
              selectedItemColor: const Color.fromARGB(255, 130, 127, 250),
              unselectedItemColor: Colors.grey,
              backgroundColor: const Color.fromARGB(255, 16, 23, 44),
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
    );
  }
}

/*
class CalculPage extends StatefulWidget{
  const CalculPage({super.key});

  @override
  State<CalculPage> createState() => _CalculPageState();
}

class _CalculPageState extends State<CalculPage>{
  int resultat=0;

  Future<void> faireCalcul() async{
    final response=await http.post( 
      Uri.parse('http://10.0.2.2:3000/calcul'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'a': 5, 'b': 7}),
    );

    if (response.statusCode == 200){
      final data=jsonDecode(response.body);
      setState(() {
        resultat=data['resultat'];
      });
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Calcul avec Node.js')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Résultat : $resultat', style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: faireCalcul,
              child: const Text('Envoyer au serveur'),
            ),
          ],
        ),
      ),
    );
  }
}*/