import 'package:flutter/material.dart';

class StatPage extends StatelessWidget {
  const StatPage({super.key});

  @override
  Widget build(BuildContext context){
    return const Center(
      child: Text(
        "Page des stats", 
        style: TextStyle(fontSize: 24),
      ),
    );
  }
}