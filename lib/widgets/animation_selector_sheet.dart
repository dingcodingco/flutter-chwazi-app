import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/touch_provider.dart';

class AnimationSelectorSheet extends StatelessWidget {
  const AnimationSelectorSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final animations = [
      AnimationOption(
        id: 'random',
        name: '랜덤',
        description: '매번 다른 애니메이션',
        icon: '🎲',
      ),
      AnimationOption(
        id: 'shark',
        name: '상어 공격',
        description: '상어가 손가락을 물어뜯어요!',
        icon: '🦈',
      ),
      AnimationOption(
        id: 'explosion',
        name: '폭발',
        description: '화려한 폭발 효과',
        icon: '💥',
      ),
      AnimationOption(
        id: 'blackhole',
        name: '블랙홀',
        description: '손가락이 빨려들어가요',
        icon: '🌌',
      ),
      AnimationOption(
        id: 'lightning',
        name: '번개',
        description: '번개가 내리쳐요!',
        icon: '⚡',
      ),
      AnimationOption(
        id: 'heart',
        name: '하트',
        description: '사랑스러운 하트 효과',
        icon: '❤️',
      ),
      AnimationOption(
        id: 'confetti',
        name: '파티',
        description: '축하 파티!',
        icon: '🎉',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '애니메이션 선택',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: animations.length,
              itemBuilder: (context, index) {
                final animation = animations[index];
                return Consumer<TouchProvider>(
                  builder: (context, touchProvider, child) {
                    final isSelected = touchProvider.selectedAnimationType == animation.id;
                    
                    return Card(
                      elevation: isSelected ? 4 : 1,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        selected: isSelected,
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              animation.icon,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                        title: Text(
                          animation.name,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(animation.description),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                        onTap: () {
                          touchProvider.setSelectedAnimationType(animation.id);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AnimationOption {
  final String id;
  final String name;
  final String description;
  final String icon;

  AnimationOption({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
  });
}