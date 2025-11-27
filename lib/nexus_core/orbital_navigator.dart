import 'package:flutter/material.dart';
import '../zephyr_screens/aurora_onboarding.dart';
import '../zephyr_screens/stellar_dashboard.dart';
import '../zephyr_screens/cascade_plinko_arena.dart';
import '../zephyr_screens/graviton_simulator.dart';
import '../zephyr_screens/trajectory_challenge.dart';
import '../zephyr_screens/lexicon_physics.dart';

class OrbitalNavigator {
  static const String onboardingRoute = '/aurora_onboarding';
  static const String dashboardRoute = '/stellar_dashboard';
  static const String plinkoRoute = '/cascade_plinko';
  static const String gravityRoute = '/graviton_sim';
  static const String trajectoryRoute = '/trajectory_game';
  static const String encyclopediaRoute = '/lexicon_physics';
  
  static Map<String, WidgetBuilder> get routeManifold => {
    onboardingRoute: (context) => const AuroraOnboardingView(),
    dashboardRoute: (context) => const StellarDashboardView(),
    plinkoRoute: (context) => const CascadePlinkoArenaView(),
    gravityRoute: (context) => const GravitonSimulatorView(),
    trajectoryRoute: (context) => const TrajectoryChallengeView(),
    encyclopediaRoute: (context) => const LexiconPhysicsView(),
  };
  
  static void navigateTo(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }
  
  static void navigateReplace(BuildContext context, String route) {
    Navigator.pushReplacementNamed(context, route);
  }
}

