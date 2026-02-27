import 'package:flutter/material.dart';

const BoxDecoration appPageGradientDecoration = BoxDecoration(
  gradient: LinearGradient(
    colors: [
      Color.fromARGB(255, 2, 1, 3),
      Color.fromARGB(255, 52, 34, 126),
      Color.fromARGB(255, 12, 7, 16),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

class AppGradientBackground extends StatelessWidget {
  final Widget child;

  const AppGradientBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: appPageGradientDecoration,
      child: child,
    );
  }
}
