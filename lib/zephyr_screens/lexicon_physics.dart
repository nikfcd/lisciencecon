import 'package:flutter/material.dart';
import '../nexus_core/chromatic_palette.dart';
import '../quantum_widgets/parallax_backdrop.dart';

class LexiconPhysicsView extends StatefulWidget {
  const LexiconPhysicsView({super.key});
  
  @override
  State<LexiconPhysicsView> createState() => _LexiconPhysicsViewState();
}

class _LexiconPhysicsViewState extends State<LexiconPhysicsView> {
  final List<_PhysicsLawEntry> _lawsCompendium = [
    _PhysicsLawEntry(
      title: "Newton's First Law",
      subtitle: "Law of Inertia",
      description: "An object at rest stays at rest and an object in motion stays in motion with the same speed and in the same direction unless acted upon by an unbalanced force.",
      formula: "ΣF = 0 → v = constant",
      icon: Icons.moving,
      category: "Mechanics",
    ),
    _PhysicsLawEntry(
      title: "Newton's Second Law",
      subtitle: "Law of Acceleration",
      description: "The acceleration of an object depends on the mass of the object and the amount of force applied. Force equals mass times acceleration.",
      formula: "F = ma",
      icon: Icons.speed,
      category: "Mechanics",
    ),
    _PhysicsLawEntry(
      title: "Newton's Third Law",
      subtitle: "Action-Reaction",
      description: "For every action, there is an equal and opposite reaction. When one body exerts a force on a second body, the second body exerts an equal force in the opposite direction.",
      formula: "F₁₂ = -F₂₁",
      icon: Icons.compare_arrows,
      category: "Mechanics",
    ),
    _PhysicsLawEntry(
      title: "Law of Universal Gravitation",
      subtitle: "Gravitational Force",
      description: "Every particle attracts every other particle with a force proportional to the product of their masses and inversely proportional to the square of the distance between them.",
      formula: "F = G(m₁m₂)/r²",
      icon: Icons.public,
      category: "Gravitation",
    ),
    _PhysicsLawEntry(
      title: "Conservation of Energy",
      subtitle: "Energy Principle",
      description: "Energy cannot be created or destroyed, only transformed from one form to another. The total energy of an isolated system remains constant.",
      formula: "ΔE = 0",
      icon: Icons.bolt,
      category: "Thermodynamics",
    ),
    _PhysicsLawEntry(
      title: "Conservation of Momentum",
      subtitle: "Momentum Principle",
      description: "In a closed system, the total momentum remains constant. The momentum before a collision equals the momentum after.",
      formula: "Σp(initial) = Σp(final)",
      icon: Icons.sync_alt,
      category: "Mechanics",
    ),
    _PhysicsLawEntry(
      title: "Ohm's Law",
      subtitle: "Electrical Resistance",
      description: "The current through a conductor between two points is directly proportional to the voltage across the two points and inversely proportional to the resistance.",
      formula: "V = IR",
      icon: Icons.electrical_services,
      category: "Electromagnetism",
    ),
    _PhysicsLawEntry(
      title: "Archimedes' Principle",
      subtitle: "Buoyancy",
      description: "Any body completely or partially submerged in a fluid experiences an upward force equal to the weight of the fluid displaced by the body.",
      formula: "F(b) = ρ × V × g",
      icon: Icons.water,
      category: "Fluid Mechanics",
    ),
    _PhysicsLawEntry(
      title: "Kinetic Energy",
      subtitle: "Energy of Motion",
      description: "The kinetic energy of an object is the energy it possesses due to its motion, dependent on its mass and velocity squared.",
      formula: "KE = ½mv²",
      icon: Icons.directions_run,
      category: "Mechanics",
    ),
    _PhysicsLawEntry(
      title: "Potential Energy",
      subtitle: "Stored Energy",
      description: "Gravitational potential energy is the energy an object possesses due to its position in a gravitational field relative to a reference point.",
      formula: "PE = mgh",
      icon: Icons.height,
      category: "Mechanics",
    ),
  ];
  
  String _selectedCategory = 'All';
  int? _expandedIndex;
  
  List<String> get _categories {
    final cats = _lawsCompendium.map((e) => e.category).toSet().toList();
    return ['All', ...cats];
  }
  
  List<_PhysicsLawEntry> get _filteredLaws {
    if (_selectedCategory == 'All') return _lawsCompendium;
    return _lawsCompendium
        .where((law) => law.category == _selectedCategory)
        .toList();
  }
  
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isCompact = screenSize.width < 600;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ChromaticPalette.deepCobalt,
        foregroundColor: ChromaticPalette.arcticWhite,
        title: const Text(
          'Physics Laws',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        elevation: 0,
      ),
      body: ParallaxBackdrop(
        assetPath: 'assets/images/lab_bg_2.png',
        overlayOpacity: 0.9,
        child: Column(
          children: [
            _buildCategorySelector(isCompact),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 12 : 24,
                  vertical: 8,
                ),
                itemCount: _filteredLaws.length,
                itemBuilder: (context, index) {
                  return _buildLawCard(_filteredLaws[index], index, isCompact);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCategorySelector(bool isCompact) {
    return Container(
      height: isCompact ? 50 : 60,
      margin: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 16,
        vertical: 12,
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
                _expandedIndex = null;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 20,
                vertical: isCompact ? 10 : 14,
              ),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? ChromaticPalette.scienceGradient
                    : null,
                color: isSelected
                    ? null
                    : ChromaticPalette.arcticWhite.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : ChromaticPalette.crystalIce,
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: ChromaticPalette.primaryAzure.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected
                        ? ChromaticPalette.arcticWhite
                        : ChromaticPalette.midnightSteel,
                    fontSize: isCompact ? 13 : 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildLawCard(_PhysicsLawEntry law, int index, bool isCompact) {
    final isExpanded = _expandedIndex == index;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: ChromaticPalette.arcticWhite.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded
              ? ChromaticPalette.primaryAzure.withValues(alpha: 0.5)
              : ChromaticPalette.crystalIce,
          width: isExpanded ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: ChromaticPalette.primaryAzure.withValues(alpha: isExpanded ? 0.15 : 0.05),
            blurRadius: isExpanded ? 16 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _expandedIndex = isExpanded ? null : index;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(isCompact ? 16 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: ChromaticPalette.scienceGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        law.icon,
                        color: ChromaticPalette.arcticWhite,
                        size: isCompact ? 22 : 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            law.title,
                            style: TextStyle(
                              color: ChromaticPalette.deepCobalt,
                              fontSize: isCompact ? 16 : 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            law.subtitle,
                            style: TextStyle(
                              color: ChromaticPalette.silverMist,
                              fontSize: isCompact ? 12 : 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: ChromaticPalette.primaryAzure,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(isCompact ? 14 : 18),
                        decoration: BoxDecoration(
                          color: ChromaticPalette.mistVeil,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.functions,
                                  color: ChromaticPalette.primaryAzure,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Formula',
                                  style: TextStyle(
                                    color: ChromaticPalette.primaryAzure,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              law.formula,
                              style: TextStyle(
                                color: ChromaticPalette.deepCobalt,
                                fontSize: isCompact ? 20 : 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        law.description,
                        style: TextStyle(
                          color: ChromaticPalette.midnightSteel.withValues(alpha: 0.85),
                          fontSize: isCompact ? 14 : 15,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: ChromaticPalette.primaryAzure.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          law.category,
                          style: TextStyle(
                            color: ChromaticPalette.primaryAzure,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhysicsLawEntry {
  final String title;
  final String subtitle;
  final String description;
  final String formula;
  final IconData icon;
  final String category;
  
  _PhysicsLawEntry({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.formula,
    required this.icon,
    required this.category,
  });
}

