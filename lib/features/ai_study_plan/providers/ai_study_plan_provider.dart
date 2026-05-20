import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/ai_study_plan_service.dart';

class AIStudyPlanState {
  final List<StudyPlanDay> planDays;
  final bool isLoading;
  final String? error;
  final int selectedDayIndex;

  const AIStudyPlanState({
    this.planDays = const [],
    this.isLoading = false,
    this.error,
    this.selectedDayIndex = 0,
  });

  AIStudyPlanState copyWith({
    List<StudyPlanDay>? planDays,
    bool? isLoading,
    String? error,
    int? selectedDayIndex,
  }) {
    return AIStudyPlanState(
      planDays: planDays ?? this.planDays,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
    );
  }
}

class AIStudyPlanNotifier extends StateNotifier<AIStudyPlanState> {
  final AIStudyPlanService _service;

  AIStudyPlanNotifier() : _service = AIStudyPlanService(), super(const AIStudyPlanState());

  bool get isConfigured => _service.isConfigured;

  Future<void> generateStudyPlan({
    required String oderId,
    required String userName,
    int planDays = 7,
    int minutesPerDay = 60,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plan = await _service.generateStudyPlan(
        oderId: oderId,
        userName: userName,
        planDays: planDays,
        minutesPerDay: minutesPerDay,
      );
      state = state.copyWith(planDays: plan, isLoading: false, selectedDayIndex: 0);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void selectDay(int index) {
    if (index >= 0 && index < state.planDays.length) {
      state = state.copyWith(selectedDayIndex: index);
    }
  }

  void clear() {
    state = const AIStudyPlanState();
  }
}

final aiStudyPlanProvider =
    StateNotifierProvider<AIStudyPlanNotifier, AIStudyPlanState>((ref) {
  return AIStudyPlanNotifier();
});

// Progress analysis provider
class AIProgressAnalysisState {
  final String? analysis;
  final bool isLoading;
  final String? error;

  const AIProgressAnalysisState({
    this.analysis,
    this.isLoading = false,
    this.error,
  });

  AIProgressAnalysisState copyWith({
    String? analysis,
    bool? isLoading,
    String? error,
  }) {
    return AIProgressAnalysisState(
      analysis: analysis ?? this.analysis,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AIProgressAnalysisNotifier extends StateNotifier<AIProgressAnalysisState> {
  final AIStudyPlanService _service;

  AIProgressAnalysisNotifier() : _service = AIStudyPlanService(), super(const AIProgressAnalysisState());

  bool get isConfigured => _service.isConfigured;

  Future<void> analyzeProgress(String oderId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final analysis = await _service.analyzeProgress(oderId);
      state = state.copyWith(analysis: analysis, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clear() {
    state = const AIProgressAnalysisState();
  }
}

final aiProgressAnalysisProvider =
    StateNotifierProvider<AIProgressAnalysisNotifier, AIProgressAnalysisState>((ref) {
  return AIProgressAnalysisNotifier();
});
