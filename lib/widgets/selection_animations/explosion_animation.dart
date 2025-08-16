import 'package:flutter/material.dart';
import 'dart:math' as math;

class ExplosionAnimation extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;
  final double animationSpeed;

  const ExplosionAnimation({
    super.key,
    required this.position,
    required this.onComplete,
    this.animationSpeed = 1.0,
  });

  @override
  State<ExplosionAnimation> createState() => _ExplosionAnimationState();
}

class _ExplosionAnimationState extends State<ExplosionAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  final List<Particle> particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (1500 / widget.animationSpeed).round()),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    // Create particles
    for (int i = 0; i < 20; i++) {
      particles.add(Particle(
        angle: (i * 18) * math.pi / 180,
        speed: 100.0 + math.Random().nextDouble() * 100,
        color: [
          Colors.red,
          Colors.orange,
          Colors.yellow,
          Colors.orange,
        ][i % 4],
        size: 5.0 + math.Random().nextDouble() * 10,
      ));
    }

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
        return Stack(
          children: [
            // Central explosion
            Positioned(
              left: widget.position.dx - 50,
              top: widget.position.dy - 50,
              child: Opacity(
                opacity: 1.0 - _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value * 3,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                        Colors.white,
                        Colors.yellow,
                        Colors.orange,
                        Colors.red.withOpacity(0.5),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.2, 0.4, 0.7, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Particles
          ...particles.map((particle) {
            final distance = _controller.value * particle.speed;
            final x = widget.position.dx + math.cos(particle.angle) * distance;
            final y = widget.position.dy + math.sin(particle.angle) * distance;
            
            return Positioned(
              left: x - particle.size / 2,
              top: y - particle.size / 2,
              child: Opacity(
                opacity: 1.0 - _fadeAnimation.value,
                child: Container(
                  width: particle.size,
                  height: particle.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: particle.color,
                    boxShadow: [
                      BoxShadow(
                        color: particle.color.withOpacity(0.5),
                        blurRadius: 5,
                        spreadRadius: 2,
                      ),
                    ],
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

class Particle {
  final double angle;
  final double speed;
  final Color color;
  final double size;

  Particle({
    required this.angle,
    required this.speed,
    required this.color,
    required this.size,
  });
}