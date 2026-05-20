import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class XpProgressBar extends StatelessWidget {
  final int currentXp;
  final int level;
  final bool showLabel;

  const XpProgressBar({
    super.key,
    required this.currentXp,
    required this.level,
    this.showLabel = true,
  });

  int get _nextLevelXp {
    int xp = 0;
    for (int i = 1; i <= level + 1; i++) {
      xp += (i * 50);
    }
    return xp;
  }

  int get _currentLevelXp {
    int xp = 0;
    for (int i = 1; i <= level; i++) {
      xp += (i * 50);
    }
    return xp;
  }

  double get _progress {
    final range = _nextLevelXp - _currentLevelXp;
    final position = currentXp - _currentLevelXp;
    return (position / range).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Level $level', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                Text('$currentXp XP', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.divider,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: _progress,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight]),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
