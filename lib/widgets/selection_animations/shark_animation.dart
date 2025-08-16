import 'package:flutter/material.dart';
import 'dart:math' as math;

class SharkAnimation extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;
  final double animationSpeed;

  const SharkAnimation({
    super.key,
    required this.position,
    required this.onComplete,
    this.animationSpeed = 1.0,
  });

  @override
  State<SharkAnimation> createState() => _SharkAnimationState();
}

class _SharkAnimationState extends State<SharkAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _swimAnimation;
  late Animation<double> _biteAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (2000 / widget.animationSpeed).round()),
      vsync: this,
    );

    _swimAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
    );

    _biteAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 0.8, curve: Curves.elasticOut),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.8, 1.0, curve: Curves.easeOut),
    );

    _controller.forward().then((_) {
      widget.onComplete();
    });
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
        final swimOffset = Offset(
          -200 + (_swimAnimation.value * 250),
          math.sin(_swimAnimation.value * math.pi * 2) * 20,
        );

        return Positioned(
          left: widget.position.dx + swimOffset.dx - 50,
          top: widget.position.dy + swimOffset.dy - 50,
          child: Opacity(
            opacity: 1.0 - _fadeAnimation.value,
            child: Transform.scale(
              scale: 0.5 + (_biteAnimation.value * 0.5),
              child: Container(
                width: 100,
                height: 100,
                child: CustomPaint(
                  painter: SharkPainter(
                    progress: _controller.value,
                    biteProgress: _biteAnimation.value,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SharkPainter extends CustomPainter {
  final double progress;
  final double biteProgress;

  SharkPainter({
    required this.progress,
    required this.biteProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[700]!
      ..style = PaintingStyle.fill;

    final finPaint = Paint()
      ..color = Colors.grey[800]!
      ..style = PaintingStyle.fill;

    // Body
    final bodyPath = Path()
      ..moveTo(size.width * 0.1, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.3, size.height * 0.2,
        size.width * 0.7, size.height * 0.5,
      )
      ..quadraticBezierTo(
        size.width * 0.3, size.height * 0.8,
        size.width * 0.1, size.height * 0.5,
      );

    // Fin
    final finPath = Path()
      ..moveTo(size.width * 0.6, size.height * 0.5)
      ..lineTo(size.width * 0.9, size.height * 0.3)
      ..lineTo(size.width * 0.9, size.height * 0.7)
      ..close();

    // Mouth with bite animation
    final mouthAngle = biteProgress * 0.5;
    final mouthPath = Path()
      ..moveTo(size.width * 0.1, size.height * 0.5)
      ..lineTo(size.width * 0.3, size.height * (0.5 - mouthAngle))
      ..lineTo(size.width * 0.3, size.height * (0.5 + mouthAngle))
      ..close();

    canvas.drawPath(bodyPath, paint);
    canvas.drawPath(finPath, finPaint);

    // Teeth
    final teethPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 3; i++) {
      final toothX = size.width * 0.15 + (i * size.width * 0.05);
      final toothY = size.height * (0.5 - mouthAngle * 0.8);
      canvas.drawPath(
        Path()
          ..moveTo(toothX, toothY)
          ..lineTo(toothX - 2, toothY + 5)
          ..lineTo(toothX + 2, toothY + 5)
          ..close(),
        teethPaint,
      );
    }

    // Eye
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.4),
      3,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.4),
      2,
      Paint()..color = Colors.black,
    );
  }

  @override
  bool shouldRepaint(SharkPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        biteProgress != oldDelegate.biteProgress;
  }
}