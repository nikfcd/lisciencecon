import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../nexus_core/chromatic_palette.dart';
import '../quantum_widgets/parallax_backdrop.dart';

class GravitonSimulatorView extends StatefulWidget {
  const GravitonSimulatorView({super.key});
  
  @override
  State<GravitonSimulatorView> createState() => _GravitonSimulatorViewState();
}

class _GravitonSimulatorViewState extends State<GravitonSimulatorView> {
  final List<_CelestialBody> _celestialBodies = [];
  Timer? _gravityTimer;
  double _gravityStrength = 1.0;
  bool _isSimulationActive = true;
  
  Offset? _attractorPosition;
  
  @override
  void initState() {
    super.initState();
    _initializeCosmos();
    _startGravitySimulation();
  }
  
  void _initializeCosmos() {
    final random = Random();
    for (int i = 0; i < 15; i++) {
      _celestialBodies.add(_CelestialBody(
        x: random.nextDouble(),
        y: random.nextDouble(),
        velocityX: (random.nextDouble() - 0.5) * 0.01,
        velocityY: (random.nextDouble() - 0.5) * 0.01,
        mass: 0.5 + random.nextDouble() * 1.5,
        hue: random.nextDouble() * 60 + 200,
      ));
    }
  }
  
  void _startGravitySimulation() {
    _gravityTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _updateGravity(),
    );
  }
  
  void _updateGravity() {
    if (!mounted || !_isSimulationActive) return;
    
    setState(() {
      for (var body in _celestialBodies) {
        if (_attractorPosition != null) {
          final dx = _attractorPosition!.dx - body.x;
          final dy = _attractorPosition!.dy - body.y;
          final distance = sqrt(dx * dx + dy * dy);
          
          if (distance > 0.02) {
            final force = _gravityStrength * 0.0005 / (distance * distance);
            body.velocityX += dx / distance * force;
            body.velocityY += dy / distance * force;
          }
        }
        
        for (var other in _celestialBodies) {
          if (body == other) continue;
          
          final dx = other.x - body.x;
          final dy = other.y - body.y;
          final distance = sqrt(dx * dx + dy * dy);
          
          if (distance > 0.03) {
            final force = _gravityStrength * 0.00002 * other.mass / (distance * distance);
            body.velocityX += dx / distance * force;
            body.velocityY += dy / distance * force;
          }
        }
        
        body.x += body.velocityX;
        body.y += body.velocityY;
        
        if (body.x < 0) {
          body.x = 0;
          body.velocityX *= -0.8;
        }
        if (body.x > 1) {
          body.x = 1;
          body.velocityX *= -0.8;
        }
        if (body.y < 0) {
          body.y = 0;
          body.velocityY *= -0.8;
        }
        if (body.y > 1) {
          body.y = 1;
          body.velocityY *= -0.8;
        }
        
        body.velocityX *= 0.998;
        body.velocityY *= 0.998;
      }
    });
  }
  
  @override
  void dispose() {
    _gravityTimer?.cancel();
    super.dispose();
  }
  
  void _resetSimulation() {
    setState(() {
      _celestialBodies.clear();
      _initializeCosmos();
      _attractorPosition = null;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isCompact = screenSize.width < 600;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ChromaticPalette.shadowIndigo,
        foregroundColor: ChromaticPalette.arcticWhite,
        title: const Text(
          'Gravity Laboratory',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isSimulationActive ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() => _isSimulationActive = !_isSimulationActive);
            },
            tooltip: _isSimulationActive ? 'Pause' : 'Resume',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetSimulation,
            tooltip: 'Reset',
          ),
        ],
      ),
      body: ParallaxBackdrop(
        assetPath: 'assets/images/lab_bg_2.png',
        overlayOpacity: 0.92,
        child: Column(
          children: [
            _buildGravityControl(isCompact),
            Expanded(
              child: _buildGravityCanvas(),
            ),
            _buildInfoPanel(isCompact),
          ],
        ),
      ),
    );
  }
  
  Widget _buildGravityControl(bool isCompact) {
    return Container(
      margin: EdgeInsets.all(isCompact ? 12 : 20),
      padding: EdgeInsets.all(isCompact ? 16 : 20),
      decoration: BoxDecoration(
        color: ChromaticPalette.arcticWhite.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ChromaticPalette.shadowIndigo.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.speed,
                color: ChromaticPalette.shadowIndigo,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Gravity Strength',
                style: TextStyle(
                  color: ChromaticPalette.midnightSteel,
                  fontSize: isCompact ? 14 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${(_gravityStrength * 100).round()}%',
                style: TextStyle(
                  color: ChromaticPalette.shadowIndigo,
                  fontSize: isCompact ? 14 : 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ChromaticPalette.shadowIndigo,
              inactiveTrackColor: ChromaticPalette.crystalIce,
              thumbColor: ChromaticPalette.shadowIndigo,
              overlayColor: ChromaticPalette.shadowIndigo.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: _gravityStrength,
              min: 0.1,
              max: 3.0,
              onChanged: (value) {
                setState(() => _gravityStrength = value);
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildGravityCanvas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanStart: (details) {
            _attractorPosition = Offset(
              details.localPosition.dx / constraints.maxWidth,
              details.localPosition.dy / constraints.maxHeight,
            );
          },
          onPanUpdate: (details) {
            setState(() {
              _attractorPosition = Offset(
                details.localPosition.dx / constraints.maxWidth,
                details.localPosition.dy / constraints.maxHeight,
              );
            });
          },
          onPanEnd: (_) {
            setState(() => _attractorPosition = null);
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: ChromaticPalette.midnightSteel.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ChromaticPalette.shadowIndigo,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: ChromaticPalette.shadowIndigo.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CustomPaint(
                painter: _GravitonCanvasPainter(
                  bodies: _celestialBodies,
                  attractorPosition: _attractorPosition,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildInfoPanel(bool isCompact) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 16 : 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.touch_app,
            color: ChromaticPalette.silverMist,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Touch and drag to create gravitational attraction',
            style: TextStyle(
              color: ChromaticPalette.silverMist,
              fontSize: isCompact ? 12 : 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CelestialBody {
  double x;
  double y;
  double velocityX;
  double velocityY;
  double mass;
  double hue;
  
  _CelestialBody({
    required this.x,
    required this.y,
    required this.velocityX,
    required this.velocityY,
    required this.mass,
    required this.hue,
  });
}

class _GravitonCanvasPainter extends CustomPainter {
  final List<_CelestialBody> bodies;
  final Offset? attractorPosition;
  
  _GravitonCanvasPainter({
    required this.bodies,
    this.attractorPosition,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    if (attractorPosition != null) {
      final attractorPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            ChromaticPalette.celestialBlue.withValues(alpha: 0.6),
            ChromaticPalette.celestialBlue.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCenter(
          center: Offset(
            attractorPosition!.dx * size.width,
            attractorPosition!.dy * size.height,
          ),
          width: 100,
          height: 100,
        ));
      
      canvas.drawCircle(
        Offset(
          attractorPosition!.dx * size.width,
          attractorPosition!.dy * size.height,
        ),
        50,
        attractorPaint,
      );
    }
    
    for (var body in bodies) {
      final x = body.x * size.width;
      final y = body.y * size.height;
      final radius = body.mass * 8;
      
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            HSLColor.fromAHSL(0.8, body.hue, 0.8, 0.6).toColor(),
            HSLColor.fromAHSL(0.0, body.hue, 0.8, 0.6).toColor(),
          ],
        ).createShader(Rect.fromCenter(
          center: Offset(x, y),
          width: radius * 4,
          height: radius * 4,
        ));
      
      canvas.drawCircle(Offset(x, y), radius * 2, glowPaint);
      
      final bodyPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            ChromaticPalette.arcticWhite,
            HSLColor.fromAHSL(1.0, body.hue, 0.8, 0.5).toColor(),
          ],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCenter(
          center: Offset(x, y),
          width: radius * 2,
          height: radius * 2,
        ));
      
      canvas.drawCircle(Offset(x, y), radius, bodyPaint);
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

