import 'package:flutter/material.dart';

class ParallaxBackdrop extends StatelessWidget {
  final String assetPath;
  final Widget child;
  final double overlayOpacity;
  
  const ParallaxBackdrop({
    super.key,
    required this.assetPath,
    required this.child,
    this.overlayOpacity = 0.85,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: overlayOpacity),
              const Color(0xFFE3F2FD).withValues(alpha: overlayOpacity - 0.1),
              Colors.white.withValues(alpha: overlayOpacity),
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

