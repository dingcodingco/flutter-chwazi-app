import 'package:flutter/material.dart';
import '../models/touch_point.dart';
import '../models/fingerprint_data.dart';

class TouchPointWidget extends StatefulWidget {
  final TouchPoint touchPoint;
  final bool isSelected;
  final double animationSpeed;
  final FingerprintData? fingerprint;

  const TouchPointWidget({
    super.key,
    required this.touchPoint,
    required this.isSelected,
    required this.animationSpeed,
    this.fingerprint,
  });

  @override
  State<TouchPointWidget> createState() => _TouchPointWidgetState();
}

class _TouchPointWidgetState extends State<TouchPointWidget>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _pulseController;
  late AnimationController _selectionController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _selectionAnimation;

  @override
  void initState() {
    super.initState();

    // Entry animation
    _scaleController = AnimationController(
      duration: Duration(milliseconds: (300 / widget.animationSpeed).round()),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );
    _scaleController.forward();

    // Pulse animation
    _pulseController = AnimationController(
      duration: Duration(milliseconds: (1500 / widget.animationSpeed).round()),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Selection animation
    _selectionController = AnimationController(
      duration: Duration(milliseconds: (500 / widget.animationSpeed).round()),
      vsync: this,
    );
    _selectionAnimation = CurvedAnimation(
      parent: _selectionController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(TouchPointWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _selectionController.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _selectionController.reverse();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _pulseController.dispose();
    _selectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseSize = 80.0 + (widget.touchPoint.pressure * 20.0);
    final hasFingerprint = widget.fingerprint != null;
    
    return Positioned(
      left: widget.touchPoint.position.dx - baseSize / 2,
      top: widget.touchPoint.position.dy - baseSize / 2,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _scaleAnimation,
          _pulseAnimation,
          _selectionAnimation,
        ]),
        builder: (context, child) {
          final scale = _scaleAnimation.value * _pulseAnimation.value;
          final selectionScale = 1.0 + (_selectionAnimation.value * 0.3);
          
          return Transform.scale(
            scale: scale * (widget.isSelected ? selectionScale : 1.0),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: baseSize,
                  height: baseSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasFingerprint 
                        ? Colors.grey.withOpacity(0.6)
                        : widget.touchPoint.color.withOpacity(0.8),
                    boxShadow: [
                      BoxShadow(
                        color: hasFingerprint
                            ? Colors.grey.withOpacity(0.3)
                            : widget.touchPoint.color.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                      if (widget.isSelected)
                        BoxShadow(
                          color: widget.touchPoint.color.withOpacity(0.6),
                          blurRadius: 30,
                          spreadRadius: 15,
                        ),
                    ],
                    border: Border.all(
                      color: hasFingerprint 
                          ? Colors.white.withOpacity(0.3)
                          : Colors.white.withOpacity(0.5),
                      width: widget.isSelected ? 4 : 2,
                    ),
                  ),
                  child: widget.isSelected
                      ? Center(
                          child: Icon(
                            Icons.star,
                            color: Colors.white,
                            size: baseSize * 0.5,
                          ),
                        )
                      : hasFingerprint
                          ? Center(
                              child: Icon(
                                Icons.lock,
                                color: Colors.white.withOpacity(0.7),
                                size: baseSize * 0.4,
                              ),
                            )
                          : null,
                ),
                if (hasFingerprint)
                  Positioned(
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.fingerprint!.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}