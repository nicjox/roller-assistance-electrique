import 'package:flutter/material.dart';

class ControlePage extends StatelessWidget{
  const ControlePage({super.key});

  @override
  Widget build(BuildContext context){
    return const Center(
      child: Text(
        "Page du contrôle",
        style: TextStyle(fontSize: 24),
      ),
    );
  }
}