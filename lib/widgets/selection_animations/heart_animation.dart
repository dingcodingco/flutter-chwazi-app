import 'package:flutter/material.dart';
import 'dart:math' as math;

class HeartAnimation extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;
  final double animationSpeed;

  const HeartAnimation({
    super.key,
    required this.position,
    required this.onComplete,
    this.animationSpeed = 1.0,
  });

  @override
  State<HeartAnimation> createState() => _HeartAnimationState();
}

class _HeartAnimationState extends State<HeartAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  final List<FloatingHeart> _hearts = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (2000 / widget.animationSpeed).round()),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: Curves.elasticOut),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
    );

    // Create floating hearts
    final random = math.Random();
    for (int i = 0; i < 8; i++) {
      _hearts.add(FloatingHeart(
        startDelay: random.nextDouble() * 0.5,
        horizontalOffset: (random.nextDouble() - 0.5) * 100,
        size: 20 + random.nextDouble() * 20,
        color: [
          Colors.red,
          Colors.pink,
          Colors.pinkAccent,
          Colors.red[300]!,
        ][i % 4],
      ));
    }

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _pulseController]),
      builder: (context, child) {
        return Stack(
          children: [
            // Main heart
            Positioned(
              left: widget.position.dx - 50,
              top: widget.position.dy - 50,
              child: Opacity(
                opacity: 1.0 - _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value * (1.0 + _pulseController.value * 0.1),
                  child: Container(
                    width: 100,
                    height: 100,
                    child: CustomPaint(
                      painter: HeartPainter(
                        color: Colors.red,
                        glowIntensity: _pulseController.value,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Floating hearts
            ..._hearts.map((heart) {
              if (_controller.value < heart.startDelay) return const SizedBox.shrink();
              
              final progress = (_controller.value - heart.startDelay) / (1.0 - heart.startDelay);
              final yOffset = -progress * 150;
              final xOffset = heart.horizontalOffset * math.sin(progress * math.pi * 2);
              
              return Positioned(
                left: widget.position.dx + xOffset - heart.size / 2,
                top: widget.position.dy + yOffset - heart.size / 2,
                child: Opacity(
                  opacity: (1.0 - progress) * (1.0 - _fadeAnimation.value),
                  child: Container(
                    width: heart.size,
                    height: heart.size,
                    child: CustomPaint(
                      painter: HeartPainter(
                        color: heart.color,
                        glowIntensity: 0,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }
}

class FloatingHeart {
  final double startDelay;
  final double horizontalOffset;
  final double size;
  final Color color;

  FloatingHeart({
    required this.startDelay,
    required this.horizontalOffset,
    required this.size,
    required this.color,
  });
}

class HeartPainter extends CustomPainter {
  final Color color;
  final double glowIntensity;

  HeartPainter({
    required this.color,
    required this.glowIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (glowIntensity > 0) {
      paint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        10 * glowIntensity,
      );
    }

    final path = Path();
    final width = size.width;
    final height = size.height;

    // Draw heart shape
    path.moveTo(width * 0.5, height * 0.25);
    path.cubicTo(
      width * 0.5, height * 0.1,
      width * 0.25, height * 0.1,
      width * 0.25, height * 0.3,
    );
    path.cubicTo(
      width * 0.25, height * 0.5,
      width * 0.5, height * 0.7,
      width * 0.5, height * 0.9,
    );
    path.cubicTo(
      width * 0.5, height * 0.7,
      width * 0.75, height * 0.5,
      width * 0.75, height * 0.3,
    );
    path.cubicTo(
      width * 0.75, height * 0.1,
      width * 0.5, height * 0.1,
      width * 0.5, height * 0.25,
    );

    canvas.drawPath(path, paint);

    // Draw glow
    if (glowIntensity > 0) {
      final glowPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      
      canvas.drawPath(path, glowPaint);
    }
  }

  @override
  bool shouldRepaint(HeartPainter oldDelegate) {
    return color != oldDelegate.color || glowIntensity != oldDelegate.glowIntensity;
  }
}