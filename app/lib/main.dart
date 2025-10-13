import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      title: 'Flutter + Node.js',
      home: CalculPage(),
    );
  }
}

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
}