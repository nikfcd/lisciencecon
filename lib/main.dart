import 'energymomentum.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'nexus_core/chromatic_palette.dart';
import 'nexus_core/orbital_navigator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GravityForce.activatePortal();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const LiscienCeconNexus());
}

class LiscienCeconNexus extends StatelessWidget {
  const LiscienCeconNexus({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liscien Cecon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ChromaticPalette.primaryAzure,
          brightness: Brightness.light,
          primary: ChromaticPalette.primaryAzure,
          secondary: ChromaticPalette.celestialBlue,
          surface: ChromaticPalette.arcticWhite,
        ),
        scaffoldBackgroundColor: ChromaticPalette.frostGlow,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 2,
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 4,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      initialRoute: OrbitalNavigator.onboardingRoute,
      routes: OrbitalNavigator.routeManifold,
    );
  }
}
