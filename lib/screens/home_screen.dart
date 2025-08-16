import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/touch_provider.dart';
import '../widgets/touch_detector_widget.dart';
import '../widgets/selection_animation_overlay.dart';
import '../widgets/creative_selection_overlay.dart';
import '../widgets/animation_selector_sheet.dart';
import '../screens/settings_screen.dart';
import '../screens/fingerprint_screen.dart';
import '../l10n/app_localizations.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  
  void _showAnimationSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return const AnimationSelectorSheet();
      },
    );
  }
  
  String _getAnimationName(String type) {
    switch (type) {
      case 'shark':
        return '🦈 상어 공격';
      case 'explosion':
        return '💥 폭발';
      case 'blackhole':
        return '🌌 블랙홀';
      case 'lightning':
        return '⚡ 번개';
      case 'heart':
        return '❤️ 하트';
      case 'confetti':
        return '🎉 파티';
      default:
        return '기본';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icon/logo.png',
              height: 32,
              width: 32,
            ),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context)?.appTitle ?? 'Touch Selector',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Touch detection area
          const TouchDetectorWidget(),
          
          // Selection animation overlay
          Consumer<TouchProvider>(
            builder: (context, touchProvider, child) {
              return SelectionAnimationOverlay(
                isSelecting: touchProvider.isSelectionInProgress,
                onAnimationComplete: () {
                  // Animation complete callback handled in provider
                },
                animationSpeed: touchProvider.animationSpeed,
              );
            },
          ),
          
          // Creative selection animations
          const CreativeSelectionOverlay(),
          
          // Selection controls at the bottom
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Selection count slider
                Consumer<TouchProvider>(
                  builder: (context, touchProvider, child) {
                    final eligibleCount = touchProvider.getEligibleTouchCount();
                    final maxSelection = eligibleCount > 1 ? eligibleCount - 1 : 9; // 최대 9명까지 설정 가능
                    
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people,
                                color: Theme.of(context).colorScheme.primary,
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '당첨자 수:',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${touchProvider.selectionCount}명',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (eligibleCount < 2)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '터치 시 실제 참가자 수에 맞게 조정됩니다',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                '1명',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Expanded(
                                child: Slider(
                                  value: touchProvider.selectionCount.toDouble().clamp(1, maxSelection.toDouble()),
                                  min: 1,
                                  max: maxSelection.toDouble().clamp(1, 10),
                                  divisions: maxSelection > 1 ? maxSelection - 1 : 1,
                                  label: '${touchProvider.selectionCount}명',
                                  onChanged: maxSelection > 1 ? (value) {
                                    touchProvider.setSelectionCount(value.round());
                                  } : null,
                                ),
                              ),
                              Text(
                                '${maxSelection}명',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                // Animation selection button
                Consumer<TouchProvider>(
                  builder: (context, touchProvider, child) {
                    return ElevatedButton.icon(
                      onPressed: () {
                        _showAnimationSelector(context);
                      },
                      icon: const Icon(Icons.animation),
                      label: Text(
                        touchProvider.selectedAnimationType == 'random'
                            ? '랜덤 애니메이션'
                            : _getAnimationName(touchProvider.selectedAnimationType),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                // Auto-start countdown indicator
                Consumer<TouchProvider>(
                  builder: (context, touchProvider, child) {
                    if (touchProvider.getEligibleTouchCount() >= 2 && 
                        touchProvider.canSelect && 
                        !touchProvider.isSelectionInProgress) {
                      return Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '3초 후 자동 시작',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
          
          // Touch count and selection info
          Positioned(
            top: 20,
            left: 20,
            child: Consumer<TouchProvider>(
              builder: (context, touchProvider, child) {
                return AnimatedOpacity(
                  opacity: touchProvider.touchPoints.isNotEmpty ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Touch count
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.touch_app,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${touchProvider.touchPoints.length}명 터치중',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Selection count badge
                      Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.stars,
                                  size: 20,
                                  color: Theme.of(context).colorScheme.onSecondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${touchProvider.selectionCount}명 선택예정',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSecondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          // Clear button
          Positioned(
            top: 20,
            right: 20,
            child: Consumer<TouchProvider>(
              builder: (context, touchProvider, child) {
                return AnimatedOpacity(
                  opacity: touchProvider.touchPoints.isNotEmpty ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: touchProvider.touchPoints.isNotEmpty
                        ? () => touchProvider.clearAllTouches()
                        : null,
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}