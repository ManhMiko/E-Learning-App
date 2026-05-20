import 'package:equatable/equatable.dart';

class NoteModel extends Equatable {
  final String id;
  final String oderId;
  final String lessonId;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteModel({
    required this.id,
    required this.oderId,
    required this.lessonId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromFirestore(String id, Map<String, dynamic> data) {
    return NoteModel(
      id: id,
      oderId: data['userId'] ?? '',
      lessonId: data['lessonId'] ?? '',
      content: data['content'] ?? '',
      createdAt: data['createdAt'] != null ? DateTime.parse(data['createdAt']) : DateTime.now(),
      updatedAt: data['updatedAt'] != null ? DateTime.parse(data['updatedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': oderId,
      'lessonId': lessonId,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  NoteModel copyWith({
    String? id,
    String? oderId,
    String? lessonId,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      oderId: oderId ?? this.oderId,
      lessonId: lessonId ?? this.lessonId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, oderId, lessonId, content, createdAt, updatedAt];
}
