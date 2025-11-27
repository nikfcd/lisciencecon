import 'package:flutter/material.dart';
import '../nexus_core/chromatic_palette.dart';
import '../nexus_core/orbital_navigator.dart';
import '../quantum_widgets/parallax_backdrop.dart';
import '../quantum_widgets/quantum_button.dart';

class AuroraOnboardingView extends StatefulWidget {
  const AuroraOnboardingView({super.key});
  
  @override
  State<AuroraOnboardingView> createState() => _AuroraOnboardingViewState();
}

class _AuroraOnboardingViewState extends State<AuroraOnboardingView>
    with TickerProviderStateMixin {
  final PageController _nebulaeController = PageController();
  int _currentVortex = 0;
  
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  
  final List<_VortexSlide> _vortexSlides = [
    _VortexSlide(
      icon: Icons.science_outlined,
      title: 'Welcome to Liscien Cecon',
      description: 'Explore the fascinating world of physics through interactive experiments and engaging simulations.',
    ),
    _VortexSlide(
      icon: Icons.blur_circular,
      title: 'Physics Playground',
      description: 'Experience gravity, momentum, and collision physics in our interactive Plinko arena and trajectory games.',
    ),
    _VortexSlide(
      icon: Icons.menu_book_outlined,
      title: 'Learn & Discover',
      description: 'Dive deep into the encyclopedia of physics laws and understand the principles governing our universe.',
    ),
  ];
  
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }
  
  @override
  void dispose() {
    _nebulaeController.dispose();
    _fadeController.dispose();
    super.dispose();
  }
  
  void _onVortexChanged(int index) {
    setState(() => _currentVortex = index);
  }
  
  void _proceedToNexus() {
    if (_currentVortex < _vortexSlides.length - 1) {
      _nebulaeController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      OrbitalNavigator.navigateReplace(
        context,
        OrbitalNavigator.dashboardRoute,
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isCompact = screenSize.width < 600;
    
    return Scaffold(
      body: ParallaxBackdrop(
        assetPath: 'assets/images/lab_bg_1.png',
        overlayOpacity: 0.88,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _nebulaeController,
                    onPageChanged: _onVortexChanged,
                    itemCount: _vortexSlides.length,
                    itemBuilder: (context, index) {
                      return _buildVortexSlide(
                        _vortexSlides[index],
                        isCompact,
                      );
                    },
                  ),
                ),
                _buildNavigationOrbit(isCompact),
                SizedBox(height: isCompact ? 20 : 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildVortexSlide(_VortexSlide slide, bool isCompact) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 24 : 48,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 1.0),
            duration: const Duration(milliseconds: 600),
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  padding: EdgeInsets.all(isCompact ? 28 : 40),
                  decoration: BoxDecoration(
                    gradient: ChromaticPalette.scienceGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: ChromaticPalette.primaryAzure.withValues(alpha: 0.4),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    slide.icon,
                    size: isCompact ? 64 : 80,
                    color: ChromaticPalette.arcticWhite,
                  ),
                ),
              );
            },
          ),
          SizedBox(height: isCompact ? 40 : 60),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isCompact ? 26 : 34,
              fontWeight: FontWeight.w800,
              color: ChromaticPalette.deepCobalt,
              letterSpacing: 0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isCompact ? 16 : 18,
              color: ChromaticPalette.midnightSteel.withValues(alpha: 0.7),
              height: 1.6,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildNavigationOrbit(bool isCompact) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 24 : 48),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _vortexSlides.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                width: _currentVortex == index ? 32 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _currentVortex == index
                      ? ChromaticPalette.primaryAzure
                      : ChromaticPalette.crystalIce,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
          SizedBox(height: isCompact ? 32 : 48),
          QuantumButton(
            label: _currentVortex == _vortexSlides.length - 1
                ? 'Get Started'
                : 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: _proceedToNexus,
            isExpanded: true,
          ),
          if (_currentVortex < _vortexSlides.length - 1) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => OrbitalNavigator.navigateReplace(
                context,
                OrbitalNavigator.dashboardRoute,
              ),
              child: Text(
                'Skip Introduction',
                style: TextStyle(
                  color: ChromaticPalette.silverMist,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VortexSlide {
  final IconData icon;
  final String title;
  final String description;
  
  _VortexSlide({
    required this.icon,
    required this.title,
    required this.description,
  });
}

