import 'package:flutter/material.dart';
import '../nexus_core/chromatic_palette.dart';
import '../nexus_core/orbital_navigator.dart';
import '../quantum_widgets/parallax_backdrop.dart';
import '../quantum_widgets/nebula_card.dart';

class StellarDashboardView extends StatefulWidget {
  const StellarDashboardView({super.key});
  
  @override
  State<StellarDashboardView> createState() => _StellarDashboardViewState();
}

class _StellarDashboardViewState extends State<StellarDashboardView>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  
  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutBack,
      ),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOut,
      ),
    );
    
    _entranceController.forward();
  }
  
  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isCompact = screenSize.width < 600;
    final crossAxisCount = screenSize.width < 400 ? 1 : (isCompact ? 2 : 3);
    
    return Scaffold(
      body: ParallaxBackdrop(
        assetPath: 'assets/images/lab_bg_2.png',
        overlayOpacity: 0.85,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildHeaderCosmos(isCompact),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 16 : 32,
                      vertical: 16,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: crossAxisCount == 1 ? 1.8 : 0.75,
                      ),
                      delegate: SliverChildListDelegate([
                        NebulaCard(
                          title: 'Calculator',
                          subtitle: 'Scientific Math',
                          icon: Icons.calculate,
                          accentColor: ChromaticPalette.primaryAzure,
                          onTap: () => OrbitalNavigator.navigateTo(
                            context,
                            OrbitalNavigator.plinkoRoute,
                          ),
                        ),
                        NebulaCard(
                          title: 'Gravity Lab',
                          subtitle: 'Gravitational Forces',
                          icon: Icons.public,
                          accentColor: ChromaticPalette.shadowIndigo,
                          onTap: () => OrbitalNavigator.navigateTo(
                            context,
                            OrbitalNavigator.gravityRoute,
                          ),
                        ),
                        NebulaCard(
                          title: 'Trajectory Game',
                          subtitle: 'Ball Navigation',
                          icon: Icons.route,
                          accentColor: ChromaticPalette.celestialBlue,
                          onTap: () => OrbitalNavigator.navigateTo(
                            context,
                            OrbitalNavigator.trajectoryRoute,
                          ),
                        ),
                        NebulaCard(
                          title: 'Physics Laws',
                          subtitle: 'Encyclopedia',
                          icon: Icons.auto_stories,
                          accentColor: ChromaticPalette.deepCobalt,
                          onTap: () => OrbitalNavigator.navigateTo(
                            context,
                            OrbitalNavigator.encyclopediaRoute,
                          ),
                        ),
                      ]),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 32),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildHeaderCosmos(bool isCompact) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 24 : 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: ChromaticPalette.scienceGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: ChromaticPalette.primaryAzure.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.science,
                  color: ChromaticPalette.arcticWhite,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Liscien Cecon',
                      style: TextStyle(
                        fontSize: isCompact ? 24 : 30,
                        fontWeight: FontWeight.w800,
                        color: ChromaticPalette.deepCobalt,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Scientific Laboratory',
                      style: TextStyle(
                        fontSize: isCompact ? 14 : 16,
                        color: ChromaticPalette.silverMist,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isCompact ? 24 : 32),
          Container(
            padding: EdgeInsets.all(isCompact ? 16 : 20),
            decoration: BoxDecoration(
              color: ChromaticPalette.arcticWhite.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: ChromaticPalette.crystalIce,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: ChromaticPalette.primaryAzure,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Explore physics through interactive experiments',
                    style: TextStyle(
                      color: ChromaticPalette.midnightSteel.withValues(alpha: 0.8),
                      fontSize: isCompact ? 14 : 15,
                      fontWeight: FontWeight.w500,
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
}

