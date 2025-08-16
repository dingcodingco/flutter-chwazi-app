import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/touch_provider.dart';
import '../l10n/app_localizations.dart';

class SelectionButton extends StatefulWidget {
  const SelectionButton({super.key});

  @override
  State<SelectionButton> createState() => _SelectionButtonState();
}

class _SelectionButtonState extends State<SelectionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTap(TouchProvider touchProvider) {
    if (!touchProvider.canSelect) return;
    
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
    
    touchProvider.selectRandomTouch();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TouchProvider>(
      builder: (context, touchProvider, child) {
        final isEnabled = touchProvider.canSelect;
        
        return AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: GestureDetector(
                onTap: isEnabled ? () => _handleTap(touchProvider) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 200,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isEnabled
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).disabledColor,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: isEnabled
                        ? [
                            BoxShadow(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.4),
                              blurRadius: 10,
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: touchProvider.isSelectionInProgress
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.onPrimary,
                              strokeWidth: 3,
                            ),
                          )
                        : Text(
                            AppLocalizations.of(context)?.selectButton ?? 'SELECT',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: isEnabled
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                          ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}