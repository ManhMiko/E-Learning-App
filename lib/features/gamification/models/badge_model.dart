import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';
import '../../../core/theme/app_colors.dart';

enum BadgeType { bronze, silver, gold, platinum }

class Badge extends Equatable {
  final String id;
  final String name;
  final String description;
  final String iconEmoji;
  final BadgeType type;
  final int xpReward;
  final int requiredValue;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconEmoji,
    required this.type,
    this.xpReward = 50,
    this.requiredValue = 1,
  });

  Color get color {
    switch (type) {
      case BadgeType.bronze: return AppColors.badgeBronze;
      case BadgeType.silver: return AppColors.badgeSilver;
      case BadgeType.gold: return AppColors.badgeGold;
      case BadgeType.platinum: return AppColors.badgePlatinum;
    }
  }

  static const List<Badge> allBadges = [
    Badge(id: 'first_lesson', name: 'Khởi đầu', description: 'Hoàn thành bài học đầu tiên', iconEmoji: '🎯', type: BadgeType.bronze, requiredValue: 1),
    Badge(id: 'course_complete', name: 'Tốt nghiệp', description: 'Hoàn thành một khóa học', iconEmoji: '🎓', type: BadgeType.silver, requiredValue: 1),
    Badge(id: 'streak_7', name: 'Siêu sao 7 ngày', description: 'Học liên tục 7 ngày', iconEmoji: '🔥', type: BadgeType.gold, requiredValue: 7),
    Badge(id: 'streak_30', name: 'Huyền thoại 30 ngày', description: 'Học liên tục 30 ngày', iconEmoji: '⭐', type: BadgeType.platinum, requiredValue: 30),
    Badge(id: 'quiz_master', name: 'Quiz Master', description: 'Hoàn thành 10 quiz với điểm tuyệt đối', iconEmoji: '🏆', type: BadgeType.gold, requiredValue: 10),
    Badge(id: 'level_5', name: 'Level 5', description: 'Đạt level 5', iconEmoji: '📊', type: BadgeType.silver, requiredValue: 5),
    Badge(id: 'level_10', name: 'Level 10', description: 'Đạt level 10', iconEmoji: '🌟', type: BadgeType.gold, requiredValue: 10),
    Badge(id: 'chat_ai', name: 'Trò chuyện với AI', description: 'Nhắn tin với AI chatbot 10 lần', iconEmoji: '🤖', type: BadgeType.bronze, requiredValue: 10),
  ];

  static Badge? getBadgeById(String id) {
    try {
      return allBadges.firstWhere((b) => b.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  List<Object?> get props => [id, name, description, iconEmoji, type, xpReward, requiredValue];
}

class BadgeCard extends StatelessWidget {
  final Badge badge;
  final bool isUnlocked;
  final VoidCallback? onTap;

  const BadgeCard({super.key, required this.badge, this.isUnlocked = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnlocked ? badge.color.withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked ? badge.color : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              badge.iconEmoji,
              style: TextStyle(fontSize: 40, color: isUnlocked ? null : Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              badge.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isUnlocked ? null : Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              badge.description,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
