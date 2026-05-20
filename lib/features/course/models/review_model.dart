import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  final String id;
  final String oderId;
  final String courseId;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.oderId,
    required this.courseId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ReviewModel(
      id: id,
      oderId: data['userId'] ?? '',
      courseId: data['courseId'] ?? '',
      rating: data['rating'] ?? 0,
      comment: data['comment'],
      createdAt: data['createdAt'] != null ? DateTime.parse(data['createdAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': oderId,
      'courseId': courseId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, oderId, courseId, rating, comment, createdAt];
}
