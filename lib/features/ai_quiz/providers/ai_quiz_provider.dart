import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/ai_quiz_generator_service.dart';
import '../../../features/quiz/models/quiz_model.dart';

class AIQuizGeneratorState {
  final Quiz? generatedQuiz;
  final bool isLoading;
  final String? error;

  const AIQuizGeneratorState({
    this.generatedQuiz,
    this.isLoading = false,
    this.error,
  });

  AIQuizGeneratorState copyWith({
    Quiz? generatedQuiz,
    bool? isLoading,
    String? error,
  }) {
    return AIQuizGeneratorState(
      generatedQuiz: generatedQuiz ?? this.generatedQuiz,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AIQuizGeneratorNotifier extends StateNotifier<AIQuizGeneratorState> {
  final AIQuizGeneratorService _service;

  AIQuizGeneratorNotifier() : _service = AIQuizGeneratorService(), super(const AIQuizGeneratorState());

  bool get isConfigured => _service.isConfigured;

  Future<void> generateQuiz({
    required String topic,
    required String courseTitle,
    int questionCount = 5,
    String? lessonContent,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final quiz = await _service.generateQuiz(
        topic: topic,
        courseTitle: courseTitle,
        questionCount: questionCount,
        lessonContent: lessonContent,
      );
      state = state.copyWith(generatedQuiz: quiz, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> generateQuizFromCourse(String courseId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final quiz = await _service.generateQuizFromCourse(courseId);
      state = state.copyWith(generatedQuiz: quiz, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clear() {
    state = const AIQuizGeneratorState();
  }
}

final aiQuizGeneratorProvider =
    StateNotifierProvider<AIQuizGeneratorNotifier, AIQuizGeneratorState>((ref) {
  return AIQuizGeneratorNotifier();
});
