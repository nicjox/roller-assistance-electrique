import 'dart:ui';
import 'package:flutter/material.dart';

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
  Widget build(BuildContext context){
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma,sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(135, 47, 56, 78).withValues(alpha: backgroundOpacity),
            border: Border.all(color: const Color.fromARGB(255, 107, 106, 119).withValues(alpha: backgroundOpacity)),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: padding,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class EntretienPage extends StatefulWidget{
  const EntretienPage({super.key});

  @override
  State<EntretienPage> createState() => _EntretienPageState();
}

class _EntretienPageState extends State<EntretienPage> {
  // Données simulées
  final Map<String, dynamic> _batteryData = {
    'gauche': 92,
    'droite': 88,
    'cycles': 47,
    'cycles_max': 300,
  };

  final Map<String, int> _wheelData = {
    'AV Gauche': 85,
    'AV Droite': 82,
    'AR Gauche': 78,
    'AR Droite': 75,
  };

  final double _distanceTotale = 245.7; // km
  final double _usureMoyenne = 80.0; // %

  final List<Map<String, dynamic>> _conseils = [
    {'texte': 'Nettoyer les roues après chaque utilisation', 'fait': true},
    {'texte': 'Recharger les batteries à 80% pour prolonger leur durée de vie', 'fait': false},
    {'texte': 'Vérifier la pression et l\'alignement des roues mensuellement', 'fait': false},
    {'texte': 'Rotation des roues recommandée tous les 50 km', 'fait': false},
  ];

  void _toggleConseil(int index) {
    setState(() {
      _conseils[index]['fait'] = !_conseils[index]['fait'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2D1B4E),
            Color(0xFF1A1034),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre principal
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                'Entretien',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Section État de la batterie
            const Text(
              'État de la batterie',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),

            FrostedGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'État général',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 16),

                  // Batteries gauche/droite
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildBatteryIndicator('Gauche', _batteryData['gauche']),
                      _buildBatteryIndicator('Droite', _batteryData['droite']),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Cycles de charge
                  _buildInfoRow(
                    'Cycles de charge',
                    '${_batteryData['cycles']} / ${_batteryData['cycles_max']}',
                  ),

                  const SizedBox(height: 16),

                  // Ligne séparatrice
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),

                  const SizedBox(height: 16),

                  // État de santé
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Batterie en bonne santé - Performance optimale. Continuez à charger régulièrement.',
                            style: TextStyle(
                              color: Colors.green[100],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section Distance totale
            const Text(
              'Distance parcourue',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            FrostedGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildDistanceInfo(),
                  const SizedBox(height: 16),
                  _buildUsureMoyenne(),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section État des roues
            const Text(
              'État des roues',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            FrostedGlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Ligne 1 : Roues avant
                  _buildWheelRow('AV Gauche', _wheelData['AV Gauche']!, 'AV Droite', _wheelData['AV Droite']!),
                  
                  const SizedBox(height: 12),
                  
                  // Ligne 2 : Roues arrière
                  _buildWheelRow('AR Gauche', _wheelData['AR Gauche']!, 'AR Droite', _wheelData['AR Droite']!),
                  
                  const SizedBox(height: 12),
                  
                  // Usure moyenne
                  _buildUsureMoyenneRouesCompact(),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section Conseils d'entretien
            const Text(
              'Conseils d\'entretien',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            FrostedGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  ..._conseils.asMap().entries.map((entry) {
                    int index = entry.key;
                    var conseil = entry.value;
                    return _buildConseilItem(
                      conseil['texte'],
                      conseil['fait'],
                      index,
                    );
                  }).toList(),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Widget pour une ligne compacte de deux roues
  Widget _buildWheelRow(String position1, int pourcentage1, String position2, int pourcentage2) {
    return Row(
      children: [
        Expanded(
          child: _buildWheelIndicatorCompact(position1, pourcentage1),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildWheelIndicatorCompact(position2, pourcentage2),
        ),
      ],
    );
  }

  // Widget pour l'indicateur de batterie
  Widget _buildBatteryIndicator(String cote, int pourcentage) {
    return Column(
      children: [
        Text(
          'Batterie $cote',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$pourcentage%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white70),
          ),
          child: Stack(
            children: [
              Container(
                width: (pourcentage / 100) * 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00FF87), Color(0xFF60EFFF)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget pour une ligne d'information
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Widget pour la distance totale
  Widget _buildDistanceInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Distance totale',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        Text(
          '${_distanceTotale.toStringAsFixed(1)} km',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Widget pour l'usure moyenne
  Widget _buildUsureMoyenne() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Usure moyenne',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        Text(
          '${_usureMoyenne.toStringAsFixed(0)}%',
          style: TextStyle(
            color: _usureMoyenne > 70 ? Colors.green : Colors.orange,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Widget pour l'indicateur de roue
  Widget _buildWheelIndicatorCompact(String position, int pourcentage) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Text(
            position,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$pourcentage%',
            style: TextStyle(
              color: pourcentage > 70 ? Colors.green : Colors.orange,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: pourcentage > 70 
                        ? [Colors.green, Colors.lightGreen]
                        : [Colors.orange, Colors.amber],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour l'usure moyenne des roues
  Widget _buildUsureMoyenneRouesCompact() {
    final moyenne = _wheelData.values.reduce((a, b) => a + b) / _wheelData.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Usure moyenne',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${moyenne.toStringAsFixed(0)}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // Widget pour les items de conseil
  Widget _buildConseilItem(String texte, bool estFait, int index) {
    return GestureDetector(
      onTap: () => _toggleConseil(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: estFait ? const Color(0xFF667EEA) : Colors.transparent,
                border: Border.all(color: Colors.white70),
                borderRadius: BorderRadius.circular(4),
              ),
              child: estFait 
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                texte,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  decoration: estFait ? TextDecoration.lineThrough : TextDecoration.none,
                  decorationColor: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}