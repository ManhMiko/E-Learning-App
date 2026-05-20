import 'package:equatable/equatable.dart';

enum LessonType { video, pdf, text, quiz }

class Lesson extends Equatable {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final String contentUrl;
  final LessonType type;
  final int order;
  final int xpReward;
  final int durationMinutes;
  final bool isCompleted;
  final bool hasQuiz;
  final DateTime createdAt;

  const Lesson({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.contentUrl,
    required this.type,
    required this.order,
    this.xpReward = 20,
    this.durationMinutes = 10,
    this.isCompleted = false,
    this.hasQuiz = false,
    required this.createdAt,
  });

  String get typeIcon {
    switch (type) {
      case LessonType.video: return '🎬';
      case LessonType.pdf: return '📄';
      case LessonType.text: return '📝';
      case LessonType.quiz: return '❓';
    }
  }

  factory Lesson.fromFirestore(String id, Map<String, dynamic> data) {
    return Lesson(
      id: id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      contentUrl: data['contentUrl'] ?? '',
      type: LessonType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => LessonType.text,
      ),
      order: data['order'] ?? 0,
      xpReward: data['xpReward'] ?? 20,
      durationMinutes: data['durationMinutes'] ?? 10,
      isCompleted: data['isCompleted'] ?? false,
      hasQuiz: data['hasQuiz'] ?? false,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courseId': courseId,
      'title': title,
      'description': description,
      'contentUrl': contentUrl,
      'type': type.name,
      'order': order,
      'xpReward': xpReward,
      'durationMinutes': durationMinutes,
      'isCompleted': isCompleted,
      'hasQuiz': hasQuiz,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Lesson copyWith({
    String? id, String? courseId, String? title, String? description,
    String? contentUrl, LessonType? type, int? order, int? xpReward,
    int? durationMinutes, bool? isCompleted, bool? hasQuiz, DateTime? createdAt,
  }) {
    return Lesson(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      description: description ?? this.description,
      contentUrl: contentUrl ?? this.contentUrl,
      type: type ?? this.type,
      order: order ?? this.order,
      xpReward: xpReward ?? this.xpReward,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      hasQuiz: hasQuiz ?? this.hasQuiz,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, courseId, title, description, contentUrl,
    type, order, xpReward, durationMinutes, isCompleted, hasQuiz, createdAt];
}
