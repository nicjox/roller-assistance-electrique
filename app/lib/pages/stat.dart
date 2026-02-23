import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../services/battery_service.dart';

class FrostedGlassCard extends StatelessWidget {
  final Widget? child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry padding;
  final double backgroundOpacity;

  const FrostedGlassCard({
    super.key,
    this.child,
    this.borderRadius = 25.0,
    this.blurSigma = 70.0,
    this.padding = const EdgeInsets.all(16.0),
    this.backgroundOpacity = 0.3,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(135, 47, 56, 78).withValues(alpha: backgroundOpacity),
            border: Border.all(color: const Color.fromARGB(255, 107, 106, 119).withValues(alpha: 0.3)),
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
  var distance = 5.0;
  var status = false;
  var vitesse_moyenne = 11.3;
  var vitesse_maximale = 15.8;
  var vitesseActuelle = 12.0;

  @override
  void initState() {
    super.initState();
    status = false;
    BatteryService.instance.level.addListener(_onBatteryChanged);
  }

  void _onBatteryChanged() {
    final hasBattery = BatteryService.instance.level.value != null;
    if (status != hasBattery) {
      setState(() {
        status = hasBattery;
      });
    }
  }

  @override
  void dispose() {
    BatteryService.instance.level.removeListener(_onBatteryChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 2, 1, 3),
            Color.fromARGB(255, 52, 34, 126),
            Color.fromARGB(255, 12, 7, 16),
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
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 150,
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 0),
                              child: Icon(
                                Icons.speed_outlined,
                                color: Colors.white70,
                                size: 40,
                              ),
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  vitesseActuelle.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 48,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'km/h',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Moy', style: TextStyle(color: Colors.white70)),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      vitesse_moyenne.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Max', style: TextStyle(color: Colors.white70)),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      vitesse_maximale.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            case 1:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Statut', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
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
                  children: [
                    const Text('Distance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          distance.toStringAsFixed(1),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'km',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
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
                    ValueListenableBuilder<int?>(
                      valueListenable: BatteryService.instance.level,
                      builder: (context, level, _) {
                        final deviceName = BatteryService.instance.deviceName.value;
                        final hasValue = level != null && level >= 0 && level <= 100;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (deviceName != null)
                              Text('Appareil: $deviceName', style: const TextStyle(color: Colors.white70)),
                            const SizedBox(height: 6),
                            if (hasValue)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 36,
                                    child: Text('${level}%', style: const TextStyle(color: Colors.white70)),
                                  ),
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: level / 100,
                                      backgroundColor: Colors.white24,
                                      color: Colors.lightGreenAccent,
                                      minHeight: 10,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ],
                              )
                            else
                              const Text(
                                'Aucun niveau de batterie disponible (connecte un appareil avec service 0x180F)',
                                style: TextStyle(color: Colors.white70),
                              ),
                          ],
                        );
                      },
                    ),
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
