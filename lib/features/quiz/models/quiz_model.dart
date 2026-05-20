import 'package:equatable/equatable.dart';

class Quiz extends Equatable {
  final String id;
  final String lessonId;
  final String title;
  final List<QuizQuestion> questions;
  final int passingScore;
  final int xpReward;
  final DateTime createdAt;

  const Quiz({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.questions,
    this.passingScore = 70,
    this.xpReward = 30,
    required this.createdAt,
  });

  factory Quiz.fromFirestore(String id, Map<String, dynamic> data) {
    return Quiz(
      id: id,
      lessonId: data['lessonId'] ?? '',
      title: data['title'] ?? '',
      questions: (data['questions'] as List<dynamic>?)
          ?.asMap()
          .entries
          .map((e) => QuizQuestion.fromMap(e.key, e.value as Map<String, dynamic>))
          .toList() ?? [],
      passingScore: data['passingScore'] ?? 70,
      xpReward: data['xpReward'] ?? 30,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'lessonId': lessonId,
      'title': title,
      'questions': questions.map((q) => q.toMap()).toList(),
      'passingScore': passingScore,
      'xpReward': xpReward,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, lessonId, title, questions, passingScore, xpReward, createdAt];
}

class QuizQuestion extends Equatable {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  factory QuizQuestion.fromMap(int index, Map<String, dynamic> data) {
    return QuizQuestion(
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctIndex: data['correctIndex'] ?? 0,
      explanation: data['explanation'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
    };
  }

  @override
  List<Object?> get props => [question, options, correctIndex, explanation];
}
