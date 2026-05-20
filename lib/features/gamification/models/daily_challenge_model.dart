import 'package:equatable/equatable.dart';

enum ChallengeType { daily, weekly }

class DailyChallengeModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final ChallengeType type;
  final String? targetLessonId;
  final String? targetCourseId;
  final int targetCount;
  final int currentCount;
  final bool isCompleted;
  final DateTime? expiresAt;
  final DateTime createdAt;

  const DailyChallengeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.type,
    this.targetLessonId,
    this.targetCourseId,
    required this.targetCount,
    this.currentCount = 0,
    this.isCompleted = false,
    this.expiresAt,
    required this.createdAt,
  });

  factory DailyChallengeModel.fromFirestore(String id, Map<String, dynamic> data) {
    return DailyChallengeModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      xpReward: data['xpReward'] ?? 0,
      type: data['type'] == 'weekly' ? ChallengeType.weekly : ChallengeType.daily,
      targetLessonId: data['targetLessonId'],
      targetCourseId: data['targetCourseId'],
      targetCount: data['targetCount'] ?? 1,
      currentCount: data['currentCount'] ?? 0,
      isCompleted: data['isCompleted'] ?? false,
      expiresAt: data['expiresAt'] != null ? DateTime.parse(data['expiresAt']) : null,
      createdAt: data['createdAt'] != null ? DateTime.parse(data['createdAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'xpReward': xpReward,
      'type': type == ChallengeType.weekly ? 'weekly' : 'daily',
      'targetLessonId': targetLessonId,
      'targetCourseId': targetCourseId,
      'targetCount': targetCount,
      'currentCount': currentCount,
      'isCompleted': isCompleted,
      'expiresAt': expiresAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  double get progress => targetCount > 0 ? (currentCount / targetCount).clamp(0.0, 1.0) : 0.0;

  DailyChallengeModel copyWith({
    String? id,
    String? title,
    String? description,
    int? xpReward,
    ChallengeType? type,
    String? targetLessonId,
    String? targetCourseId,
    int? targetCount,
    int? currentCount,
    bool? isCompleted,
    DateTime? expiresAt,
    DateTime? createdAt,
  }) {
    return DailyChallengeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      xpReward: xpReward ?? this.xpReward,
      type: type ?? this.type,
      targetLessonId: targetLessonId ?? this.targetLessonId,
      targetCourseId: targetCourseId ?? this.targetCourseId,
      targetCount: targetCount ?? this.targetCount,
      currentCount: currentCount ?? this.currentCount,
      isCompleted: isCompleted ?? this.isCompleted,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, title, description, xpReward, type, targetLessonId, targetCourseId, targetCount, currentCount, isCompleted, expiresAt, createdAt];
}
