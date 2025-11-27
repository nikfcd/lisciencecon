import 'package:flutter/material.dart';

class ChromaticPalette {
  static const Color primaryAzure = Color(0xFF1565C0);
  static const Color deepCobalt = Color(0xFF0D47A1);
  static const Color celestialBlue = Color(0xFF42A5F5);
  static const Color arcticWhite = Color(0xFFFFFFFF);
  static const Color frostGlow = Color(0xFFF5F9FF);
  static const Color mistVeil = Color(0xFFE3F2FD);
  static const Color shadowIndigo = Color(0xFF1A237E);
  static const Color crystalIce = Color(0xFFBBDEFB);
  static const Color midnightSteel = Color(0xFF263238);
  static const Color silverMist = Color(0xFF90A4AE);
  
  static LinearGradient get scienceGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepCobalt, primaryAzure, celestialBlue],
  );
  
  static LinearGradient get frostOverlay => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      arcticWhite.withValues(alpha: 0.9),
      mistVeil.withValues(alpha: 0.7),
    ],
  );
}

