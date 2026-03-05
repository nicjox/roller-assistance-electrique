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

class ControlePage extends StatefulWidget {
  // Vitesse affichée (décorrélée du slider)
  final double vitesse;
  // Callback pour les changements du slider (optionnel)
  final ValueChanged<double>? onSliderChanged;
  const ControlePage({super.key, this.vitesse = 30, this.onSliderChanged});
  @override
  State<ControlePage> createState() => _ControlePageState();
}

class _ControlePageState extends State<ControlePage>
    with SingleTickerProviderStateMixin {
  // Valeur interne du slider (consigne), indépendante de la vitesse affichée
  double _sliderValue = 30; // 0..100
  double _targetValue = 30; // Valeur cible vers laquelle animer
  bool _isOn = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

  void _togglePower() {
    setState(() {
      _isOn = !_isOn;
      // Lorsque le bouton passe à OFF, ramener le slider à 0
      if (!_isOn) {
        _animateToValue(0);
      }
    });
  }

  void _animateToValue(double target) {
    _targetValue = target;

    // Animation progressive uniquement si la valeur augmente
    if (target > _sliderValue) {
      // Calculer la durée en fonction de la distance (vitesse constante)
      // Vitesse : 50 unités par seconde (ajustable)
      const unitsPerSecond = 30.0;
      final distance = target - _sliderValue;
      final duration = Duration(
        milliseconds: ((distance / unitsPerSecond) * 1000).round(),
      );

      _animationController.duration = duration;

      _animation =
          Tween<double>(begin: _sliderValue, end: _targetValue).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.linear, // Accélération linéaire
            ),
          )..addListener(() {
            setState(() {
              _sliderValue = _animation.value;
            });
          });

      _animationController.forward(from: 0);
    } else {
      // Diminution instantanée
      setState(() {
        _sliderValue = target;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Initialise le slider à la valeur de vitesse pour démarrer aligné visuellement
    _sliderValue = widget.vitesse.clamp(0, 100).toDouble();
    _targetValue = _sliderValue;

    // Animation controller pour la progression lente (2 secondes)
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: _sliderValue,
      end: _sliderValue,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Couleur dynamique du track: du vert vers rouge en fonction de la position
  Color get _dynamicTrackColor {
    final t = (_sliderValue / 100).clamp(0.0, 1.0);
    return Color.lerp(
      Colors.green,
      Colors.redAccent,
      t,
    )!.withValues(alpha: 1.0);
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
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: MasonryGridView.count(
          crossAxisCount: 1,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          itemCount: 1,
          itemBuilder: (context, index) {
            return FrostedGlassCard(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 480;
                  final controller = _buildController(context);
                  return isWide
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: controller,
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: controller,
                        );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildController(BuildContext context) {
    final textColor = Colors.white;
    return [
      // Bouton ON/OFF
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isOn
                  ? Colors.greenAccent.shade400
                  : const Color.fromARGB(255, 120, 120, 120),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _togglePower,
            icon: Icon(_isOn ? Icons.power : Icons.power_off),
            label: Text(_isOn ? 'ON' : 'OFF'),
          ),
        ],
      ),
      const SizedBox(width: 24, height: 24),
      // Bloc vitesse: slider vertical seul (sans boutons + / -)
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Vitesse',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 420,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 100,
                          activeTrackColor: _dynamicTrackColor,
                          inactiveTrackColor: Colors.white24,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 0,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 0,
                          ),
                          tickMarkShape: const RoundSliderTickMarkShape(
                            tickMarkRadius: 0,
                          ),
                          showValueIndicator: ShowValueIndicator.never,
                        ),
                        child: Slider(
                          value: _sliderValue,
                          min: 0,
                          max: 100,
                          divisions: 100,
                          onChanged: _isOn
                              ? (v) {
                                  _animateToValue(v);
                                  final cb = widget.onSliderChanged;
                                  if (cb != null) cb(v);
                                }
                              : null, // Désactiver le slider si OFF
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      widget.vitesse.toStringAsFixed(0),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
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
              ],
            ),
          ),
        ],
      ),
    ];
  }
}
