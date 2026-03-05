import 'dart:ui';
import 'package:flutter/material.dart';
import '../config/app_background.dart';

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

class TutorielsPage extends StatefulWidget{
  const TutorielsPage({super.key});

  @override
  State<TutorielsPage> createState() => _TutorielsPageState();
}

class _TutorielsPageState extends State<TutorielsPage>{
  String _selectedLevel = 'Débutant';

  final Map<String, bool> _expandedLessons = {
    'porter_rollers': false,
    'position_base': false,
    'premiers_deplacements': false,
    'freinage_t': false,
    'virage_carving': false,
    'freinage_avance': false,
    'gestion_assistance': false,
    'technique_groupe': false,
    'optimisation_batterie': false,
    'conduite_tout_terrain': false,
  };

  // État des checkboxes pour chaque niveau
  final Map<String, Map<String, bool>> _lessonCompletion = {
    'Débutant': {
      'porter_rollers': false,
      'position_base': false,
      'premiers_deplacements': false,
      'freinage_t': false,
    },
    'Intermédiaire': {
      'virage_carving': false,
      'freinage_avance': false,
      'gestion_assistance': false,
    },
    'Avancé': {
      'technique_groupe': false,
      'optimisation_batterie': false,
      'conduite_tout_terrain': false,
    },
  };

  void _changeLevel(String level) {
    setState(() {
      _selectedLevel = level;
    });
  }

  int _getCompletedCount() {
    final levelLessons = _lessonCompletion[_selectedLevel] ?? {};
    return levelLessons.values.where((completed) => completed).length;
  }

  int _getTotalLessons() {
    final levelLessons = _lessonCompletion[_selectedLevel] ?? {};
    return levelLessons.length;
  }

  void _toggleLessonCompletion(String level, String lessonKey) {
    setState(() {
      final currentValue = _lessonCompletion[level]?[lessonKey] ?? false;
      _lessonCompletion[level]?[lessonKey] = !currentValue;
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context){
    return AppGradientBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Votre progression
            const Text(
              'Votre progression',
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
                  Row(
                    children: [
                      Expanded(
                        child: _ProgressTab(
                          'Débutant',
                          isSelected: _selectedLevel == 'Débutant',
                          onTap: () => _changeLevel('Débutant'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ProgressTab(
                          'Intermédiaire',
                          isSelected: _selectedLevel == 'Intermédiaire',
                          onTap: () => _changeLevel('Intermédiaire'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ProgressTab(
                          'Avancé',
                          isSelected: _selectedLevel == 'Avancé',
                          onTap: () => _changeLevel('Avancé'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${_getCompletedCount()} / ${_getTotalLessons()} leçons complétées',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            
            // Ligne séparatrice
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.3),
            ),
            
            const SizedBox(height: 24),
            
            // Section Consignes de sécurité
            const Text(
              'Consignes de sécurité',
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
                  _buildSafetyItem(
                    'Équipement de protection',
                    'Porter TOUJOURS un casque, des genouillères, coudières et protège-poignets.',
                  ),
                  const SizedBox(height: 16),
                  _buildSafetyItem(
                    'Vérifications avant départ',
                    'Contrôler la batterie, l\'état des roues, les fixations et la connectivité.',
                  ),
                  const SizedBox(height: 16),
                  _buildSafetyItem(
                    'Conditions météo',
                    'Éviter la pluie, surfaces mouillées réduisent l\'adhérence de 60%.',
                  ),
                  const SizedBox(height: 16),
                  _buildSafetyItem(
                    'Circulation',
                    'Respecter le code de la route, rester visible, anticiper les véhicules.',
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Section Leçons selon le niveau sélectionné
            Text(
              'Leçons - Niveau $_selectedLevel',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Leçons Débutant
            if (_selectedLevel == 'Débutant') 
              FrostedGlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildExpandableLesson(
                      'Débutant',
                      'porter_rollers',
                      'Porter les rollers correctement',
                      '5 min',
                      _buildLessonContent(
                        'Porter les rollers correctement',
                        '5 min',
                        [
                          'Assurez-vous que vos pieds sont bien plats dans les rollers',
                          'Serrez les lacets/boucles de bas en haut progressivement',
                          'Le talon doit être bien calé, sans mouvement latéral',
                          'Vérifiez que vous pouvez bouger les orteils confortablement',
                          'Testez la stabilité en vous levant doucement',
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildExpandableLesson(
                      'Débutant',
                      'position_base',
                      'Position de base et équilibre',
                      '10 min',
                      _buildLessonContent(
                        'Position de base et équilibre',
                        '10 min',
                        [
                          'Pliez légèrement les genoux',
                          'Baissez votre centre de gravité',
                          'Gardez le dos droit et regardez devant vous',
                          'Positionnez un pied légèrement devant l\'autre',
                          'Écartez les bras pour l\'équilibre',
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildExpandableLesson(
                      'Débutant',
                      'premiers_deplacements',
                      'Premiers déplacements',
                      '15 min',
                      _buildLessonContent(
                        'Premiers déplacements',
                        '15 min',
                        [
                          'Commencez par de petits pas',
                          'Pratiquez la poussée latérale',
                          'Apprenez à transférer votre poids',
                          'Exercices de slalom entre des cônes',
                          'Travaillez la fluidité du mouvement',
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildExpandableLesson(
                      'Débutant',
                      'freinage_t',
                      'Freinage en T (essentiel)',
                      '20 min',
                      _buildLessonContent(
                        'Freinage en T (essentiel)',
                        '20 min',
                        [
                          'Positionnez un pied perpendiculairement à l\'autre',
                          'Exercez une pression progressive sur le frein',
                          'Gardez le poids sur la jambe avant',
                          'Pratiquez à différentes vitesses',
                          'Maîtrisez l\'arrêt d\'urgence',
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Leçons Intermédiaire
            if (_selectedLevel == 'Intermédiaire')
              FrostedGlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildExpandableLesson(
                      'Intermédiaire',
                      'virage_carving',
                      'Virage et carving',
                      '25 min',
                      _buildLessonContent(
                        'Virage et carving',
                        '25 min',
                        [
                          'Maîtriser les virages serrés à haute vitesse',
                          'Technique de carving pour une meilleure adhérence',
                          'Contrôle du poids du corps dans les virages',
                          'Exercices de slalom serré',
                          'Gestion de la vitesse en courbe',
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildExpandableLesson(
                      'Intermédiaire',
                      'freinage_avance',
                      'Freinage avancé',
                      '20 min',
                      _buildLessonContent(
                        'Freinage avancé',
                        '20 min',
                        [
                          'Freinage d\'urgence en descente',
                          'Techniques de freinage parallèle',
                          'Contrôle de la distance d\'arrêt',
                          'Freinage sur surfaces glissantes',
                          'Coordination freinage/équilibre',
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildExpandableLesson(
                      'Intermédiaire',
                      'gestion_assistance',
                      'Gestion de l\'assistance électrique',
                      '15 min',
                      _buildLessonContent(
                        'Gestion de l\'assistance électrique',
                        '15 min',
                        [
                          'Optimiser l\'autonomie de la batterie',
                          'Réglage des niveaux d\'assistance',
                          'Utilisation du mode éco vs performance',
                          'Recharge et entretien de la batterie',
                          'Diagnostic des problèmes électriques',
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Leçons Avancé
            if (_selectedLevel == 'Avancé')
              FrostedGlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildExpandableLesson(
                      'Avancé',
                      'technique_groupe',
                      'Technique de groupe',
                      '30 min',
                      _buildLessonContent(
                        'Technique de groupe',
                        '30 min',
                        [
                          'Communication en groupe',
                          'Positionnement dans un peloton',
                          'Relais et collaboration',
                          'Gestion des différences de niveau',
                          'Sécurité en groupe',
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildExpandableLesson(
                      'Avancé',
                      'optimisation_batterie',
                      'Optimisation de la batterie',
                      '20 min',
                      _buildLessonContent(
                        'Optimisation de la batterie',
                        '20 min',
                        [
                          'Maximiser l\'autonomie selon le parcours',
                          'Gestion intelligente de la puissance',
                          'Techniques de recharge rapide',
                          'Entretien préventif de la batterie',
                          'Diagnostic avancé des performances',
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildExpandableLesson(
                      'Avancé',
                      'conduite_tout_terrain',
                      'Conduite tout-terrain',
                      '25 min',
                      _buildLessonContent(
                        'Conduite tout-terrain',
                        '25 min',
                        [
                          'Techniques pour surfaces irrégulières',
                          'Gestion des dénivelés et pentes',
                          'Adaptation aux différents revêtements',
                          'Sécurité en environnement naturel',
                          'Équipement spécifique tout-terrain',
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Section Astuces pro
            const Text(
              'Astuces pro',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            FrostedGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProTip(
                    'Entraînez-vous régulièrement',
                    '15 min par jour vaut mieux que 2h une fois par semaine',
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildProTip(
                    'Filmez-vous',
                    'Analysez votre technique en vidéo accélère les progrès',
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildProTip(
                    'Échauffement essentiel',
                    '5 min d\'échauffement réduit les risques de blessure de 70%',
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Widget pour les leçons déroulantes avec checkbox
  Widget _buildExpandableLesson(String level, String lessonKey, String title, String duration, Widget content) {
    final isCompleted = _lessonCompletion[level]?[lessonKey] ?? false;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: ExpansionTile(
        key: Key(lessonKey),
        initiallyExpanded: _expandedLessons[lessonKey] ?? false,
        onExpansionChanged: (expanded) {
          setState(() {
            _expandedLessons[lessonKey] = expanded;
          });
        },
        title: Row(
          children: [
            // Checkbox
            GestureDetector(
              onTap: () => _toggleLessonCompletion(level, lessonKey),
              child: Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: isCompleted ? const Color(0xFF667EEA) : Colors.transparent,
                  border: Border.all(color: Colors.white70),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: isCompleted 
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                      ),
                    ),
                  ),
                  Text(
                    duration,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        trailing: Icon(
          _expandedLessons[lessonKey]! ? Icons.expand_less : Icons.expand_more,
          color: Colors.white70,
        ),
        children: [content],
      ),
    );
  }

  // Contenu détaillé d'une leçon
  Widget _buildLessonContent(String title, String duration, List<String> steps) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre de la leçon détaillée
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                duration,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Étapes numérotées
          ...steps.asMap().entries.map((entry) {
            int index = entry.key + 1;
            String step = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white70),
                    ),
                    child: Center(
                      child: Text(
                        '$index',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          
          const SizedBox(height: 16),
          
          // Section Tutoriel vidéo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tutoriel vidéo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_circle_filled_rounded,
                      color: Colors.white70,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour les items de sécurité
  Widget _buildSafetyItem(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // Widget pour les astuces pro
  Widget _buildProTip(String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressTab extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback? onTap;

  const _ProgressTab(this.text, {required this.isSelected, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF667EEA) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF667EEA) : Colors.white70,
          ),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}