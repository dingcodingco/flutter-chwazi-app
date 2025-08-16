import 'package:flutter/material.dart';
import 'dart:math' as math;

class ConfettiAnimation extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;
  final double animationSpeed;

  const ConfettiAnimation({
    super.key,
    required this.position,
    required this.onComplete,
    this.animationSpeed = 1.0,
  });

  @override
  State<ConfettiAnimation> createState() => _ConfettiAnimationState();
}

class _ConfettiAnimationState extends State<ConfettiAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<ConfettiParticle> particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (3000 / widget.animationSpeed).round()),
      vsync: this,
    );

    // Create confetti particles
    final random = math.Random();
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
      Colors.pink,
      Colors.cyan,
    ];

    for (int i = 0; i < 50; i++) {
      particles.add(ConfettiParticle(
        color: colors[random.nextInt(colors.length)],
        angle: random.nextDouble() * 2 * math.pi,
        velocity: 100 + random.nextDouble() * 200,
        size: Size(
          5 + random.nextDouble() * 10,
          10 + random.nextDouble() * 15,
        ),
        rotationSpeed: random.nextDouble() * 2 * math.pi,
        gravity: 300 + random.nextDouble() * 200,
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
          children: particles.map((particle) {
            final t = _controller.value;
            final velocity = particle.velocity * (1 - t * 0.5);
            final x = widget.position.dx + 
                     math.cos(particle.angle) * velocity * t;
            final y = widget.position.dy + 
                     math.sin(particle.angle) * velocity * t +
                     0.5 * particle.gravity * t * t;

            if (y > MediaQuery.of(context).size.height) {
              return const SizedBox.shrink();
            }

            return Positioned(
              left: x - particle.size.width / 2,
              top: y - particle.size.height / 2,
              child: Transform.rotate(
                angle: particle.rotationSpeed * t,
                child: Opacity(
                  opacity: 1.0 - (t * 0.3),
                  child: Container(
                    width: particle.size.width,
                    height: particle.size.height,
                    decoration: BoxDecoration(
                      color: particle.color,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: particle.color.withOpacity(0.3),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class ConfettiParticle {
  final Color color;
  final double angle;
  final double velocity;
  final Size size;
  final double rotationSpeed;
  final double gravity;

  ConfettiParticle({
    required this.color,
    required this.angle,
    required this.velocity,
    required this.size,
    required this.rotationSpeed,
    required this.gravity,
  });
}