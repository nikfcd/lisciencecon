import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../nexus_core/chromatic_palette.dart';
import '../quantum_widgets/parallax_backdrop.dart';

class TrajectoryChallengeView extends StatefulWidget {
  const TrajectoryChallengeView({super.key});
  
  @override
  State<TrajectoryChallengeView> createState() => _TrajectoryChallengeViewState();
}

class _TrajectoryChallengeViewState extends State<TrajectoryChallengeView> {
  final List<_BarrierElement> _barriers = [];
  _ProjectileSphere? _activeSphere;
  Timer? _physicsEngine;
  int _successCount = 0;
  int _attemptCount = 0;
  Offset? _launchStart;
  Offset? _launchEnd;
  int _currentLevel = 1;
  
  Rect get _targetZone => const Rect.fromLTWH(0.75, 0.35, 0.2, 0.3);
  
  @override
  void initState() {
    super.initState();
    _generateBarriers();
    _initPhysicsEngine();
  }
  
  void _generateBarriers() {
    _barriers.clear();
    
    if (_currentLevel == 1) {
      _barriers.add(_BarrierElement(
        rect: const Rect.fromLTWH(0.4, 0.55, 0.03, 0.15),
        type: _BarrierType.block,
      ));
    } else if (_currentLevel == 2) {
      _barriers.add(_BarrierElement(
        rect: const Rect.fromLTWH(0.35, 0.25, 0.03, 0.18),
        type: _BarrierType.block,
      ));
      _barriers.add(_BarrierElement(
        rect: const Rect.fromLTWH(0.5, 0.55, 0.03, 0.18),
        type: _BarrierType.block,
      ));
    } else {
      _barriers.add(_BarrierElement(
        rect: const Rect.fromLTWH(0.3, 0.3, 0.03, 0.15),
        type: _BarrierType.block,
      ));
      _barriers.add(_BarrierElement(
        rect: const Rect.fromLTWH(0.5, 0.5, 0.03, 0.15),
        type: _BarrierType.block,
      ));
      _barriers.add(_BarrierElement(
        rect: const Rect.fromLTWH(0.6, 0.2, 0.03, 0.12),
        type: _BarrierType.block,
      ));
    }
  }
  
  void _initPhysicsEngine() {
    _physicsEngine = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _updateProjectile(),
    );
  }
  
  void _updateProjectile() {
    if (!mounted || _activeSphere == null) return;
    
    setState(() {
      final sphere = _activeSphere!;
      
      sphere.velocityY += 0.0005;
      sphere.x += sphere.velocityX;
      sphere.y += sphere.velocityY;
      
      for (var barrier in _barriers) {
        if (_checkCollision(sphere, barrier)) {
          _handleCollision(sphere, barrier);
        }
      }
      
      if (_targetZone.contains(Offset(sphere.x, sphere.y))) {
        _successCount++;
        _activeSphere = null;
        
        if (_successCount % 3 == 0 && _currentLevel < 3) {
          _currentLevel++;
          _generateBarriers();
        }
      }
      
      if (sphere.x < 0 || sphere.x > 1 || sphere.y > 1.2 || sphere.y < -0.1) {
        _activeSphere = null;
      }
    });
  }
  
  bool _checkCollision(_ProjectileSphere sphere, _BarrierElement barrier) {
    return sphere.x > barrier.rect.left - 0.015 &&
           sphere.x < barrier.rect.right + 0.015 &&
           sphere.y > barrier.rect.top - 0.015 &&
           sphere.y < barrier.rect.bottom + 0.015;
  }
  
  void _handleCollision(_ProjectileSphere sphere, _BarrierElement barrier) {
    final centerX = barrier.rect.center.dx;
    final centerY = barrier.rect.center.dy;
    
    final dx = sphere.x - centerX;
    final dy = sphere.y - centerY;
    
    if (dx.abs() / barrier.rect.width > dy.abs() / barrier.rect.height) {
      sphere.velocityX *= -0.8;
      sphere.x = dx > 0 ? barrier.rect.right + 0.02 : barrier.rect.left - 0.02;
    } else {
      sphere.velocityY *= -0.8;
      sphere.y = dy > 0 ? barrier.rect.bottom + 0.02 : barrier.rect.top - 0.02;
    }
  }
  
  void _launchSphere() {
    if (_launchStart == null || _launchEnd == null) return;
    
    final dx = (_launchStart!.dx - _launchEnd!.dx) * 0.02;
    final dy = (_launchStart!.dy - _launchEnd!.dy) * 0.02;
    
    setState(() {
      _activeSphere = _ProjectileSphere(
        x: 0.08,
        y: 0.5,
        velocityX: dx.clamp(-0.04, 0.04),
        velocityY: dy.clamp(-0.04, 0.04),
      );
      _attemptCount++;
      _launchStart = null;
      _launchEnd = null;
    });
  }
  
  void _resetChallenge() {
    setState(() {
      _activeSphere = null;
      _successCount = 0;
      _attemptCount = 0;
      _currentLevel = 1;
      _generateBarriers();
    });
  }
  
  @override
  void dispose() {
    _physicsEngine?.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isCompact = screenSize.width < 600;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ChromaticPalette.celestialBlue,
        foregroundColor: ChromaticPalette.arcticWhite,
        title: const Text(
          'Trajectory Challenge',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetChallenge,
            tooltip: 'New Challenge',
          ),
        ],
      ),
      body: ParallaxBackdrop(
        assetPath: 'assets/images/lab_bg_1.png',
        overlayOpacity: 0.88,
        child: Column(
          children: [
            _buildScorePanel(isCompact),
            Expanded(
              child: _buildTrajectoryCanvas(),
            ),
            _buildLaunchInstructions(isCompact),
          ],
        ),
      ),
    );
  }
  
  Widget _buildScorePanel(bool isCompact) {
    final accuracy = _attemptCount > 0
        ? (_successCount / _attemptCount * 100).round()
        : 0;
    
    return Container(
      margin: EdgeInsets.all(isCompact ? 12 : 20),
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: isCompact ? 12 : 16,
      ),
      decoration: BoxDecoration(
        color: ChromaticPalette.arcticWhite.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ChromaticPalette.celestialBlue.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Hits', '$_successCount', Icons.check_circle, isCompact),
          _buildStatItem('Level', '$_currentLevel', Icons.trending_up, isCompact),
          _buildStatItem('Accuracy', '$accuracy%', Icons.analytics, isCompact),
        ],
      ),
    );
  }
  
  Widget _buildStatItem(String label, String value, IconData icon, bool isCompact) {
    return Column(
      children: [
        Icon(
          icon,
          color: ChromaticPalette.celestialBlue,
          size: isCompact ? 20 : 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: ChromaticPalette.deepCobalt,
            fontSize: isCompact ? 18 : 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: ChromaticPalette.silverMist,
            fontSize: isCompact ? 11 : 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
  
  Widget _buildTrajectoryCanvas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanStart: (details) {
            setState(() {
              _launchStart = details.localPosition;
              _launchEnd = details.localPosition;
            });
          },
          onPanUpdate: (details) {
            setState(() {
              _launchEnd = details.localPosition;
            });
          },
          onPanEnd: (_) {
            _launchSphere();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: ChromaticPalette.arcticWhite.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ChromaticPalette.crystalIce,
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CustomPaint(
                painter: _TrajectoryCanvasPainter(
                  barriers: _barriers,
                  sphere: _activeSphere,
                  targetZone: _targetZone,
                  launchStart: _launchStart,
                  launchEnd: _launchEnd,
                  canvasSize: Size(constraints.maxWidth, constraints.maxHeight),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildLaunchInstructions(bool isCompact) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 16 : 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.swipe,
                color: ChromaticPalette.celestialBlue,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Drag to aim and release to launch',
                style: TextStyle(
                  color: ChromaticPalette.midnightSteel,
                  fontSize: isCompact ? 14 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Guide the ball to the green target zone',
            style: TextStyle(
              color: ChromaticPalette.silverMist,
              fontSize: isCompact ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectileSphere {
  double x;
  double y;
  double velocityX;
  double velocityY;
  
  _ProjectileSphere({
    required this.x,
    required this.y,
    required this.velocityX,
    required this.velocityY,
  });
}

enum _BarrierType { block }

class _BarrierElement {
  final Rect rect;
  final _BarrierType type;
  
  _BarrierElement({
    required this.rect,
    required this.type,
  });
}

class _TrajectoryCanvasPainter extends CustomPainter {
  final List<_BarrierElement> barriers;
  final _ProjectileSphere? sphere;
  final Rect targetZone;
  final Offset? launchStart;
  final Offset? launchEnd;
  final Size canvasSize;
  
  _TrajectoryCanvasPainter({
    required this.barriers,
    required this.sphere,
    required this.targetZone,
    required this.launchStart,
    required this.launchEnd,
    required this.canvasSize,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final targetPaint = Paint()
      ..color = Colors.green.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    
    final targetRect = Rect.fromLTWH(
      targetZone.left * size.width,
      targetZone.top * size.height,
      targetZone.width * size.width,
      targetZone.height * size.height,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(targetRect, const Radius.circular(12)),
      targetPaint,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(targetRect, const Radius.circular(12)),
      Paint()
        ..color = Colors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    
    final barrierPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          ChromaticPalette.primaryAzure,
          ChromaticPalette.deepCobalt,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    for (var barrier in barriers) {
      final rect = Rect.fromLTWH(
        barrier.rect.left * size.width,
        barrier.rect.top * size.height,
        barrier.rect.width * size.width,
        barrier.rect.height * size.height,
      );
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        barrierPaint,
      );
    }
    
    final launcherPaint = Paint()
      ..color = ChromaticPalette.celestialBlue
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(0.08 * size.width, 0.5 * size.height),
      14,
      launcherPaint,
    );
    
    canvas.drawCircle(
      Offset(0.08 * size.width, 0.5 * size.height),
      14,
      Paint()
        ..color = ChromaticPalette.deepCobalt
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    
    if (launchStart != null && launchEnd != null) {
      final arrowPaint = Paint()
        ..color = ChromaticPalette.primaryAzure
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(launchStart!, launchEnd!, arrowPaint);
      
      final angle = atan2(
        launchEnd!.dy - launchStart!.dy,
        launchEnd!.dx - launchStart!.dx,
      );
      
      final arrowHead = Path();
      arrowHead.moveTo(launchEnd!.dx, launchEnd!.dy);
      arrowHead.lineTo(
        launchEnd!.dx - 15 * cos(angle - 0.4),
        launchEnd!.dy - 15 * sin(angle - 0.4),
      );
      arrowHead.moveTo(launchEnd!.dx, launchEnd!.dy);
      arrowHead.lineTo(
        launchEnd!.dx - 15 * cos(angle + 0.4),
        launchEnd!.dy - 15 * sin(angle + 0.4),
      );
      
      canvas.drawPath(arrowHead, arrowPaint);
    }
    
    if (sphere != null) {
      final spherePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            ChromaticPalette.arcticWhite,
            ChromaticPalette.celestialBlue,
          ],
        ).createShader(Rect.fromCenter(
          center: Offset(sphere!.x * size.width, sphere!.y * size.height),
          width: 30,
          height: 30,
        ));
      
      canvas.drawCircle(
        Offset(sphere!.x * size.width, sphere!.y * size.height),
        12,
        spherePaint,
      );
      
      canvas.drawCircle(
        Offset(sphere!.x * size.width, sphere!.y * size.height),
        12,
        Paint()
          ..color = ChromaticPalette.deepCobalt
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
