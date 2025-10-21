import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class FrostedGlassCard extends StatelessWidget {
  final Widget? child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry padding;
  final double backgroundOpacity;

  const FrostedGlassCard({
    super.key,
    this.child,
    this.borderRadius = 20.0,
    this.blurSigma = 20.0,
    this.padding = const EdgeInsets.all(16.0),
    this.backgroundOpacity = 0.2,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 66, 66, 66).withOpacity(backgroundOpacity),
            border: Border.all(color: const Color.fromARGB(255, 42, 0, 83).withOpacity(0.3)),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: padding,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class StatPage extends StatefulWidget {
  const StatPage({super.key});

  @override
  State<StatPage> createState() => _StatPageState();
}

class _StatPageState extends State<StatPage> {
  var left_battery = 81;
  var right_battery = 76;
  var distance = 5.0;
  var status = false;
  var vitesse_moyenne = 11.3;
  var vitesse_maximale = 15.8;

  @override
  void initState() {
    super.initState();
    status = false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 0, 0, 0),
            Color.fromARGB(119, 79, 73, 164),
            Color.fromARGB(255, 0, 0, 0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      width: double.infinity,
      height: double.infinity,
      child: MasonryGridView.count(
        crossAxisCount: 1,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        itemCount: 6,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Statistiques', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 16),
                    Text('Vitesse moyenne: $vitesse_moyenne km/h', style: const TextStyle(color: Colors.white70)),
                    Text('Vitesse maximale: $vitesse_maximale km/h', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              );
            case 1:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    if (status)
                      Text('Connecté', style: TextStyle(color: Colors.greenAccent.shade400, fontWeight: FontWeight.bold))
                    else
                      Text('Déconnecté', style: TextStyle(color: Colors.redAccent.shade400, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            case 2:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Distance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 8),
                    // Affichage simple; si besoin, formatter avec intl
                  ],
                ),
              );
            case 3:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Batterie', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Gauche', style: TextStyle(color: Colors.white70)),
                        Text('$left_battery%', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: left_battery / 100, backgroundColor: Colors.white24, color: Colors.lightGreenAccent),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Droite', style: TextStyle(color: Colors.white70)),
                        Text('$right_battery%', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: right_battery / 100, backgroundColor: Colors.white24, color: Colors.lightGreenAccent),
                  ],
                ),
              );
            case 4:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Distance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('$distance km', style: const TextStyle(fontSize: 16, color: Colors.white70)),
                  ],
                ),
              );
            default:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}