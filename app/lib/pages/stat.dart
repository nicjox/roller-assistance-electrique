import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../config/app_background.dart';
import '../services/battery_service.dart';
import '../services/gyro_service.dart';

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
            color: const Color.fromARGB(
              135,
              47,
              56,
              78,
            ).withValues(alpha: backgroundOpacity),
            border: Border.all(
              color: const Color.fromARGB(
                255,
                107,
                106,
                119,
              ).withValues(alpha: 0.3),
            ),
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
  var vitesseMoyenne = 11.3;
  var vitesseMaximale = 15.8;
  var vitesseActuelle = 12.0;

  @override
  Widget build(BuildContext context) {
    return AppGradientBackground(
      child: MasonryGridView.count(
        crossAxisCount: 1,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        itemCount: 3,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    SpeedGauge(
                      speed: vitesseActuelle,
                      averageSpeed: vitesseMoyenne,
                      maxSpeed: vitesseMaximale,
                    ),
                  ],
                ),
              );
            case 1:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Distance',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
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
            case 2:
              return FrostedGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Batterie',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ValueListenableBuilder<bool>(
                      valueListenable: BatteryService.instance.isConnected,
                      builder: (context, isConnected, _) {
                        final deviceName = BatteryService.instance.deviceName.value;
                        const leftLevel = 81;
                        const rightLevel = 76;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (deviceName != null && isConnected)
                              Text(
                                'Appareil: $deviceName',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 62,
                                  child: Text(
                                    'Gauche',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ),
                                SizedBox(
                                  width: 38,
                                  child: Text(
                                    '$leftLevel%',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: leftLevel / 100,
                                    backgroundColor: Colors.white24,
                                    color: Colors.lightGreenAccent,
                                    minHeight: 10,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 62,
                                  child: Text(
                                    'Droite',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ),
                                SizedBox(
                                  width: 38,
                                  child: Text(
                                    '$rightLevel%',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: rightLevel / 100,
                                    backgroundColor: Colors.white24,
                                    color: Colors.lightGreenAccent,
                                    minHeight: 10,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text(
                                'Valeurs simulées (batteries non connectées actuellement)',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ValueListenableBuilder<GyroReading?>(
                              valueListenable: GyroService.instance.reading,
                              builder: (context, reading, _) {
                                if (reading == null) {
                                  return const Text(
                                    'Gyroscope: en attente de donnees BLE',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  );
                                }

                                return Text(
                                  'Gyroscope X:${reading.x.toStringAsFixed(2)}  Y:${reading.y.toStringAsFixed(2)}  Z:${reading.z.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                );
                              },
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

class SpeedGauge extends StatelessWidget {
  final double speed;
  final double averageSpeed;
  final double maxSpeed;
  final double minGaugeSpeed;
  final double maxGaugeSpeed;

  const SpeedGauge({
    super.key,
    required this.speed,
    required this.averageSpeed,
    required this.maxSpeed,
    this.minGaugeSpeed = 0,
    this.maxGaugeSpeed = 30,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SpeedGaugePainter(
                speed: speed,
                minSpeed: minGaugeSpeed,
                maxSpeed: maxGaugeSpeed,
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    speed.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const Text(
                    'km/h',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Moy', style: TextStyle(color: Colors.white70)),
                Text(
                  averageSpeed.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('Max', style: TextStyle(color: Colors.white70)),
                Text(
                  maxSpeed.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedGaugePainter extends CustomPainter {
  final double speed;
  final double minSpeed;
  final double maxSpeed;

  _SpeedGaugePainter({
    required this.speed,
    required this.minSpeed,
    required this.maxSpeed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.36;
    const startAngle = 3.141592653589793;
    const sweepAngle = 3.141592653589793;

    final backgroundPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color.fromARGB(255, 102, 187, 106),
          Color.fromARGB(255, 255, 238, 88),
          Color.fromARGB(255, 239, 83, 80),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(arcRect, startAngle, sweepAngle, false, backgroundPaint);

    final clampedSpeed = speed.clamp(minSpeed, maxSpeed);
    final progress = ((clampedSpeed - minSpeed) / (maxSpeed - minSpeed)).clamp(
      0.0,
      1.0,
    );
    canvas.drawArc(
      arcRect,
      startAngle,
      sweepAngle * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeedGaugePainter oldDelegate) {
    return oldDelegate.speed != speed ||
        oldDelegate.minSpeed != minSpeed ||
        oldDelegate.maxSpeed != maxSpeed;
  }
}
