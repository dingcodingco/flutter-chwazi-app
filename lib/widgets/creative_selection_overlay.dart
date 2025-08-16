import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/touch_provider.dart';
import './selection_animations/shark_animation.dart';
import './selection_animations/explosion_animation.dart';
import './selection_animations/blackhole_animation.dart';
import './selection_animations/lightning_animation.dart';
import './selection_animations/heart_animation.dart';
import './selection_animations/confetti_animation.dart';

class CreativeSelectionOverlay extends StatefulWidget {
  const CreativeSelectionOverlay({super.key});

  @override
  State<CreativeSelectionOverlay> createState() => _CreativeSelectionOverlayState();
}

class _CreativeSelectionOverlayState extends State<CreativeSelectionOverlay> {
  final List<Widget> _activeAnimations = [];
  int _animationIdCounter = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<TouchProvider>(
      builder: (context, touchProvider, child) {
        // Check if selection just completed
        if (touchProvider.selectedTouches.isNotEmpty && 
            !touchProvider.isSelectionInProgress) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showAnimations(touchProvider);
          });
        }

        return Stack(
          children: _activeAnimations,
        );
      },
    );
  }

  void _showAnimations(TouchProvider touchProvider) {
    final selectedTouches = List.from(touchProvider.selectedTouches);
    
    for (final touch in selectedTouches) {
      final animationType = touchProvider.selectedAnimationType == 'random'
          ? touchProvider.getRandomAnimationType()
          : touchProvider.selectedAnimationType;
      
      final animationKey = 'animation_${_animationIdCounter++}';
      final animation = _createAnimation(
        key: Key(animationKey),
        type: animationType,
        position: touch.position,
        animationSpeed: touchProvider.animationSpeed,
        onComplete: () {
          setState(() {
            _activeAnimations.removeWhere((widget) => widget.key == Key(animationKey));
          });
          
          // Reset selection after all animations complete
          if (_activeAnimations.isEmpty) {
            touchProvider.resetSelection();
          }
        },
      );

      setState(() {
        _activeAnimations.add(animation);
      });
    }
  }

  Widget _createAnimation({
    required Key key,
    required String type,
    required Offset position,
    required double animationSpeed,
    required VoidCallback onComplete,
  }) {
    switch (type) {
      case 'shark':
        return SharkAnimation(
          key: key,
          position: position,
          animationSpeed: animationSpeed,
          onComplete: onComplete,
        );
      case 'explosion':
        return ExplosionAnimation(
          key: key,
          position: position,
          animationSpeed: animationSpeed,
          onComplete: onComplete,
        );
      case 'blackhole':
        return BlackholeAnimation(
          key: key,
          position: position,
          animationSpeed: animationSpeed,
          onComplete: onComplete,
        );
      case 'lightning':
        return LightningAnimation(
          key: key,
          position: position,
          animationSpeed: animationSpeed,
          onComplete: onComplete,
        );
      case 'heart':
        return HeartAnimation(
          key: key,
          position: position,
          animationSpeed: animationSpeed,
          onComplete: onComplete,
        );
      case 'confetti':
        return ConfettiAnimation(
          key: key,
          position: position,
          animationSpeed: animationSpeed,
          onComplete: onComplete,
        );
      default:
        return ExplosionAnimation(
          key: key,
          position: position,
          animationSpeed: animationSpeed,
          onComplete: onComplete,
        );
    }
  }
}