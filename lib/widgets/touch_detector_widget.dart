import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/touch_provider.dart';
import '../widgets/touch_point_widget.dart';
import '../l10n/app_localizations.dart';

class TouchDetectorWidget extends StatefulWidget {
  const TouchDetectorWidget({super.key});

  @override
  State<TouchDetectorWidget> createState() => _TouchDetectorWidgetState();
}

class _TouchDetectorWidgetState extends State<TouchDetectorWidget> {
  @override
  Widget build(BuildContext context) {
    return Consumer<TouchProvider>(
      builder: (context, touchProvider, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) {
                // Check if touch is within bounds
                if (event.localPosition.dx >= 0 &&
                    event.localPosition.dx <= constraints.maxWidth &&
                    event.localPosition.dy >= 0 &&
                    event.localPosition.dy <= constraints.maxHeight) {
                  touchProvider.addTouchPoint(
                    event.pointer,
                    event.localPosition,
                    pressure: event.pressure,
                  );
                }
              },
              onPointerMove: (event) {
                // Check if touch is within bounds
                if (event.localPosition.dx >= 0 &&
                    event.localPosition.dx <= constraints.maxWidth &&
                    event.localPosition.dy >= 0 &&
                    event.localPosition.dy <= constraints.maxHeight) {
                  touchProvider.updateTouchPoint(
                    event.pointer,
                    event.localPosition,
                    pressure: event.pressure,
                  );
                }
              },
              onPointerUp: (event) {
                touchProvider.removeTouchPoint(event.pointer);
              },
              onPointerCancel: (event) {
                touchProvider.removeTouchPoint(event.pointer);
              },
              child: Container(
                color: Colors.transparent,
                child: Stack(
                  children: [
                    // Background
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Theme.of(context).colorScheme.surface,
                            Theme.of(context).colorScheme.surface.withOpacity(0.95),
                          ],
                        ),
                      ),
                    ),
                    // Touch points
                    ...touchProvider.touchPoints.entries.map((entry) {
                      return TouchPointWidget(
                        key: ValueKey(entry.key),
                        touchPoint: entry.value,
                        isSelected: touchProvider.selectedTouches.any((t) => t.id == entry.key),
                        animationSpeed: touchProvider.animationSpeed,
                        fingerprint: touchProvider.touchFingerprints[entry.key],
                      );
                    }),
                    // Instructions overlay
                    if (touchProvider.touchPoints.isEmpty)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.touch_app,
                              size: 80,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              AppLocalizations.of(context)?.touchInstruction ?? 'Touch the screen with multiple fingers',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppLocalizations.of(context)?.minimumTouches ?? 'Minimum 2 touches required',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}