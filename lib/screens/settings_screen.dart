import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/touch_provider.dart';
import '../l10n/app_localizations.dart';
import '../screens/fingerprint_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.settings ?? 'Settings'),
        centerTitle: true,
      ),
      body: Consumer<TouchProvider>(
        builder: (context, touchProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Sound Settings
              Card(
                child: SwitchListTile(
                  title: Text(l10n?.soundEffects ?? 'Sound Effects'),
                  subtitle: Text(l10n?.soundEffectsDesc ?? 'Enable touch and selection sounds'),
                  value: touchProvider.soundEnabled,
                  onChanged: (value) {
                    touchProvider.setSoundEnabled(value);
                  },
                  secondary: const Icon(Icons.volume_up),
                ),
              ),
              const SizedBox(height: 8),
              
              // Haptic Feedback
              Card(
                child: SwitchListTile(
                  title: Text(l10n?.hapticFeedback ?? 'Haptic Feedback'),
                  subtitle: Text(l10n?.hapticFeedbackDesc ?? 'Enable vibration on touch'),
                  value: touchProvider.hapticEnabled,
                  onChanged: (value) {
                    touchProvider.setHapticEnabled(value);
                  },
                  secondary: const Icon(Icons.vibration),
                ),
              ),
              const SizedBox(height: 8),
              
              // Animation Speed
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.speed),
                          const SizedBox(width: 16),
                          Text(
                            l10n?.animationSpeed ?? 'Animation Speed',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n?.animationSpeedDesc ?? 'Adjust the speed of animations',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(l10n?.slow ?? 'Slow'),
                          Expanded(
                            child: Slider(
                              value: touchProvider.animationSpeed,
                              min: 0.5,
                              max: 2.0,
                              divisions: 6,
                              label: '${touchProvider.animationSpeed.toStringAsFixed(1)}x',
                              onChanged: (value) {
                                touchProvider.setAnimationSpeed(value);
                              },
                            ),
                          ),
                          Text(l10n?.fast ?? 'Fast'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Fingerprint Management (Hidden Feature)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.fingerprint),
                  title: const Text('지문 관리'),
                  subtitle: const Text('특정 사용자를 선택에서 제외'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FingerprintScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              
              // Selection History
              if (touchProvider.selectionHistory.isNotEmpty) ...[
                Text(
                  l10n?.recentSelections ?? 'Recent Selections',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (int i = 0; i < touchProvider.selectionHistory.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  l10n?.touchPoint(touchProvider.selectionHistory[i]) ?? 
                                    'Touch Point #${touchProvider.selectionHistory[i]}',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              
              const SizedBox(height: 24),
              
              // About Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.about ?? 'About',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n?.aboutDesc ?? 
                          'Touch Selector is a multi-touch group selection tool for deciding who goes first in games or activities.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${l10n?.version ?? 'Version'} 1.0.0',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}