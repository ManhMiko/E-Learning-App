import 'package:equatable/equatable.dart';

class BookmarkModel extends Equatable {
  final String id;
  final String oderId;
  final String lessonId;
  final DateTime createdAt;

  const BookmarkModel({
    required this.id,
    required this.oderId,
    required this.lessonId,
    required this.createdAt,
  });

  factory BookmarkModel.fromFirestore(String id, Map<String, dynamic> data) {
    return BookmarkModel(
      id: id,
      oderId: data['userId'] ?? '',
      lessonId: data['lessonId'] ?? '',
      createdAt: data['createdAt'] != null ? DateTime.parse(data['createdAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': oderId,
      'lessonId': lessonId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, oderId, lessonId, createdAt];
}
