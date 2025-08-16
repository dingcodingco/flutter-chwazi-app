import 'package:flutter/material.dart';
import 'dart:math' as math;

class BlackholeAnimation extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;
  final double animationSpeed;

  const BlackholeAnimation({
    super.key,
    required this.position,
    required this.onComplete,
    this.animationSpeed = 1.0,
  });

  @override
  State<BlackholeAnimation> createState() => _BlackholeAnimationState();
}

class _BlackholeAnimationState extends State<BlackholeAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _rotationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pullAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (2000 / widget.animationSpeed).round()),
      vsync: this,
    );

    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    );

    _pullAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeInBack),
    );

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _rotationController]),
      builder: (context, child) {
        return Positioned(
          left: widget.position.dx - 75,
          top: widget.position.dy - 75,
          child: SizedBox(
            width: 150,
            height: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Swirling effect
                Transform.rotate(
                  angle: _rotationController.value * 2 * math.pi,
                  child: Transform.scale(
                    scale: _scaleAnimation.value * 2,
                    child: CustomPaint(
                      size: const Size(150, 150),
                      painter: SwirlPainter(
                        progress: _controller.value,
                      ),
                    ),
                  ),
                ),
                // Black hole center
                Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    width: 50 + (_pullAnimation.value * 30),
                    height: 50 + (_pullAnimation.value * 30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.black,
                          Colors.deepPurple[900]!,
                          Colors.deepPurple[700]!.withOpacity(0.5),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.3, 0.7, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ),
                // Pulled finger effect
                Transform.scale(
                  scale: 1.0 - _pullAnimation.value,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(1.0 - _pullAnimation.value),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SwirlPainter extends CustomPainter {
  final double progress;

  SwirlPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (int i = 0; i < 5; i++) {
      paint.color = Colors.deepPurple.withOpacity(0.3 - (i * 0.05));
      
      final path = Path();
      for (double angle = 0; angle < 2 * math.pi; angle += 0.1) {
        final radius = 20 + (i * 10) + (angle * 5);
        final spiralOffset = Offset(
          center.dx + radius * math.cos(angle + progress * 2 * math.pi),
          center.dy + radius * math.sin(angle + progress * 2 * math.pi),
        );
        
        if (angle == 0) {
          path.moveTo(spiralOffset.dx, spiralOffset.dy);
        } else {
          path.lineTo(spiralOffset.dx, spiralOffset.dy);
        }
      }
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(SwirlPainter oldDelegate) {
    return progress != oldDelegate.progress;
  }
}