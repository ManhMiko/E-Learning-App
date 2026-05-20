import 'package:equatable/equatable.dart';

class Course extends Equatable {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String category;
  final int totalLessons;
  final int completedLessons;
  final String instructorName;
  final bool isPremium;
  final int xpReward;
  final DateTime createdAt;
  final bool isPublished;

  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.category,
    this.totalLessons = 0,
    this.completedLessons = 0,
    required this.instructorName,
    this.isPremium = false,
    this.xpReward = 100,
    required this.createdAt,
    this.isPublished = true,
  });

  double get progress => totalLessons > 0 ? completedLessons / totalLessons : 0;

  factory Course.fromFirestore(String id, Map<String, dynamic> data) {
    return Course(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      totalLessons: data['totalLessons'] ?? 0,
      completedLessons: data['completedLessons'] ?? 0,
      instructorName: data['instructorName'] ?? 'Unknown',
      isPremium: data['isPremium'] ?? false,
      xpReward: data['xpReward'] ?? 100,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
      isPublished: data['isPublished'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'totalLessons': totalLessons,
      'completedLessons': completedLessons,
      'instructorName': instructorName,
      'isPremium': isPremium,
      'xpReward': xpReward,
      'createdAt': createdAt.toIso8601String(),
      'isPublished': isPublished,
    };
  }

  Course copyWith({
    String? id, String? title, String? description, String? imageUrl,
    String? category, int? totalLessons, int? completedLessons,
    String? instructorName, bool? isPremium, int? xpReward,
    DateTime? createdAt, bool? isPublished,
  }) {
    return Course(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      totalLessons: totalLessons ?? this.totalLessons,
      completedLessons: completedLessons ?? this.completedLessons,
      instructorName: instructorName ?? this.instructorName,
      isPremium: isPremium ?? this.isPremium,
      xpReward: xpReward ?? this.xpReward,
      createdAt: createdAt ?? this.createdAt,
      isPublished: isPublished ?? this.isPublished,
    );
  }

  @override
  List<Object?> get props => [id, title, description, imageUrl, category,
    totalLessons, completedLessons, instructorName, isPremium, xpReward,
    createdAt, isPublished];
}
