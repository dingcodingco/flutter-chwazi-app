import 'package:flutter/material.dart';
import 'dart:math' as math;

class SelectionAnimationOverlay extends StatefulWidget {
  final bool isSelecting;
  final VoidCallback onAnimationComplete;
  final double animationSpeed;

  const SelectionAnimationOverlay({
    super.key,
    required this.isSelecting,
    required this.onAnimationComplete,
    required this.animationSpeed,
  });

  @override
  State<SelectionAnimationOverlay> createState() => _SelectionAnimationOverlayState();
}

class _SelectionAnimationOverlayState extends State<SelectionAnimationOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (2000 / widget.animationSpeed).round()),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 4 * math.pi,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.2),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0),
        weight: 20,
      ),
    ]).animate(_controller);

    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0),
        weight: 20,
      ),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });
  }

  @override
  void didUpdateWidget(SelectionAnimationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelecting && !oldWidget.isSelecting) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isSelecting) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          color: Colors.black.withValues(alpha: 0.3 * _opacityAnimation.value),
          child: Center(
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Transform.rotate(
                angle: _rotationAnimation.value,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 4,
                    ),
                  ),
                  child: CustomPaint(
                    painter: RouletteWheelPainter(
                      progress: _controller.value,
                      primaryColor: Theme.of(context).colorScheme.primary,
                    ),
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

class RouletteWheelPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;

  RouletteWheelPainter({
    required this.progress,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Draw rotating segments
    const segmentCount = 8;
    final segmentAngle = 2 * math.pi / segmentCount;
    
    for (int i = 0; i < segmentCount; i++) {
      final startAngle = i * segmentAngle + (progress * 2 * math.pi);
      final sweepAngle = segmentAngle * 0.8;
      
      paint.color = primaryColor.withValues(
        alpha: (0.3 + 0.7 * math.sin(progress * 4 * math.pi + i * segmentAngle)).clamp(0.0, 1.0),
      );
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.8),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }

    // Draw center indicator
    final indicatorPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, 10, indicatorPaint);
  }

  @override
  bool shouldRepaint(RouletteWheelPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}