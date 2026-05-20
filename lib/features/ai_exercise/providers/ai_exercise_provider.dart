import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/ai_exercise_generator_service.dart';

class AIExerciseState {
  final List<AIExercise> exercises;
  final bool isLoading;
  final String? error;
  final int currentExerciseIndex;
  final Map<int, dynamic> userAnswers;

  const AIExerciseState({
    this.exercises = const [],
    this.isLoading = false,
    this.error,
    this.currentExerciseIndex = 0,
    this.userAnswers = const {},
  });

  AIExerciseState copyWith({
    List<AIExercise>? exercises,
    bool? isLoading,
    String? error,
    int? currentExerciseIndex,
    Map<int, dynamic>? userAnswers,
  }) {
    return AIExerciseState(
      exercises: exercises ?? this.exercises,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentExerciseIndex: currentExerciseIndex ?? this.currentExerciseIndex,
      userAnswers: userAnswers ?? this.userAnswers,
    );
  }
}

class AIExerciseNotifier extends StateNotifier<AIExerciseState> {
  final AIExerciseGeneratorService _service;

  AIExerciseNotifier() : _service = AIExerciseGeneratorService(), super(const AIExerciseState());

  bool get isConfigured => _service.isConfigured;

  Future<void> generateExercises({
    required String topic,
    required String lessonTitle,
    String? lessonContent,
    int exerciseCount = 4,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final exercises = await _service.generateExercises(
        topic: topic,
        lessonTitle: lessonTitle,
        lessonContent: lessonContent,
        exerciseCount: exerciseCount,
      );
      state = state.copyWith(exercises: exercises, isLoading: false, currentExerciseIndex: 0, userAnswers: {});
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> generateExercisesFromLesson(String lessonId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final exercises = await _service.generateExercisesFromLesson(lessonId);
      state = state.copyWith(exercises: exercises, isLoading: false, currentExerciseIndex: 0, userAnswers: {});
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setAnswer(int index, dynamic answer) {
    final newAnswers = Map<int, dynamic>.from(state.userAnswers);
    newAnswers[index] = answer;
    state = state.copyWith(userAnswers: newAnswers);
  }

  void nextExercise() {
    if (state.currentExerciseIndex < state.exercises.length - 1) {
      state = state.copyWith(currentExerciseIndex: state.currentExerciseIndex + 1);
    }
  }

  void previousExercise() {
    if (state.currentExerciseIndex > 0) {
      state = state.copyWith(currentExerciseIndex: state.currentExerciseIndex - 1);
    }
  }

  void goToExercise(int index) {
    if (index >= 0 && index < state.exercises.length) {
      state = state.copyWith(currentExerciseIndex: index);
    }
  }

  void clear() {
    state = const AIExerciseState();
  }
}

final aiExerciseProvider =
    StateNotifierProvider<AIExerciseNotifier, AIExerciseState>((ref) {
  return AIExerciseNotifier();
});
