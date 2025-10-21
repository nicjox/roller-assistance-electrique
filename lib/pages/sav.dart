import 'package:flutter/material.dart';

class SavPage extends StatelessWidget{
  const SavPage({super.key});

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text("SAV"),
        backgroundColor: Colors.blueAccent,
      ),
      body: const Center(child: Text("Page SAV", style: TextStyle(fontSize: 24)),),
    );
  }
}