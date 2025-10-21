import 'package:flutter/material.dart';
import 'pages/stat.dart';
import 'pages/controle.dart';
import 'pages/trajet.dart';
import 'pages/entretien.dart';
import 'pages/tutoriels.dart';
import 'pages/sav.dart';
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
      title: 'Exemple Rubans Flutter',
      home: MainNavigation(),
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
    ControlePage(),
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
      //ruban haut
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text('App Roller à Assistance Électrique'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Acceuil',
            onPressed: () {
              setState(() {
                _indexPage = 0;
              });
            }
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

      body: _pages[_indexPage],

      //ruban bas
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indexPage,
        onTap: _onBottomTap,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.speed), label: "Stat"),
          BottomNavigationBarItem(icon: Icon(Icons.phone), label: "Contrôle"),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Trajet"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Entretien"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Tutoriels"),
        ],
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