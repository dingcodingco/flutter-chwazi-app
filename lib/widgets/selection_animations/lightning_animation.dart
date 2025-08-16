import 'package:flutter/material.dart';
import 'dart:math' as math;

class LightningAnimation extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;
  final double animationSpeed;

  const LightningAnimation({
    super.key,
    required this.position,
    required this.onComplete,
    this.animationSpeed = 1.0,
  });

  @override
  State<LightningAnimation> createState() => _LightningAnimationState();
}

class _LightningAnimationState extends State<LightningAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _strikeAnimation;
  late Animation<double> _flashAnimation;
  final List<Offset> _lightningPath = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (1000 / widget.animationSpeed).round()),
      vsync: this,
    );

    _strikeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    );

    _flashAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.5, curve: Curves.easeOut),
    );

    // Generate lightning path
    _generateLightningPath();

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  void _generateLightningPath() {
    final random = math.Random();
    _lightningPath.clear();
    
    double x = 0;
    double y = -200;
    
    _lightningPath.add(Offset(x, y));
    
    while (y < 0) {
      x += (random.nextDouble() - 0.5) * 40;
      y += 20 + random.nextDouble() * 30;
      _lightningPath.add(Offset(x, y));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            // Flash effect
            if (_flashAnimation.value > 0)
              Positioned.fill(
                child: Container(
                  color: Colors.white.withOpacity(_flashAnimation.value * 0.5),
                ),
              ),
            // Lightning bolt
            Positioned(
              left: widget.position.dx,
              top: widget.position.dy,
              child: CustomPaint(
                size: const Size(200, 400),
                painter: LightningPainter(
                  path: _lightningPath,
                  progress: _strikeAnimation.value,
                  glow: _flashAnimation.value,
                ),
              ),
            ),
            // Impact effect
            Positioned(
              left: widget.position.dx - 30,
              top: widget.position.dy - 30,
              child: Opacity(
                opacity: _flashAnimation.value,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white,
                        Colors.yellow,
                        Colors.blue.withOpacity(0.5),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.3, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class LightningPainter extends CustomPainter {
  final List<Offset> path;
  final double progress;
  final double glow;

  LightningPainter({
    required this.path,
    required this.progress,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (path.isEmpty || progress == 0) return;

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = Colors.blue.withOpacity(0.5)
      ..strokeWidth = 10.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final lightningPath = Path();
    final pathLength = (path.length * progress).round();

    for (int i = 0; i < pathLength; i++) {
      if (i == 0) {
        lightningPath.moveTo(path[i].dx, path[i].dy);
      } else {
        lightningPath.lineTo(path[i].dx, path[i].dy);
      }
    }

    // Draw glow
    if (glow > 0) {
      canvas.drawPath(lightningPath, glowPaint);
    }

    // Draw main lightning
    canvas.drawPath(lightningPath, paint);

    // Draw branches
    final random = math.Random(42); // Fixed seed for consistent branches
    for (int i = 1; i < pathLength - 1; i += 2) {
      if (random.nextDouble() > 0.7) {
        final branchPath = Path();
        branchPath.moveTo(path[i].dx, path[i].dy);
        final branchEnd = Offset(
          path[i].dx + (random.nextDouble() - 0.5) * 30,
          path[i].dy + random.nextDouble() * 20,
        );
        branchPath.lineTo(branchEnd.dx, branchEnd.dy);
        
        final branchPaint = Paint()
          ..color = Colors.white.withOpacity(0.7)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        
        canvas.drawPath(branchPath, branchPaint);
      }
    }
  }

  @override
  bool shouldRepaint(LightningPainter oldDelegate) {
    return progress != oldDelegate.progress || glow != oldDelegate.glow;
  }
}