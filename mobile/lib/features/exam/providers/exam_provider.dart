import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exam_model.dart';
import '../../../core/network/api_client.dart';
import '../../../features/tickets/models/ticket_model.dart';

// ---- Exam Session State ----
class ExamState {
  final ExamSessionModel? session;
  final int currentIndex;
  final Map<int, int> answers; // question_id -> selected_option
  final bool isSubmitting;
  final ExamResultModel? result;
  final String? error;
  final bool isLoading;
  final int secondsElapsed;

  const ExamState({
    this.session,
    this.currentIndex = 0,
    this.answers = const {},
    this.isSubmitting = false,
    this.result,
    this.error,
    this.isLoading = false,
    this.secondsElapsed = 0,
  });

  ExamState copyWith({
    ExamSessionModel? session,
    int? currentIndex,
    Map<int, int>? answers,
    bool? isSubmitting,
    ExamResultModel? result,
    String? error,
    bool? isLoading,
    int? secondsElapsed,
  }) {
    return ExamState(
      session: session ?? this.session,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      result: result ?? this.result,
      error: error,
      isLoading: isLoading ?? this.isLoading,
      secondsElapsed: secondsElapsed ?? this.secondsElapsed,
    );
  }

  QuestionModel? get currentQuestion {
    if (session == null || currentIndex >= session!.questions.length) return null;
    return session!.questions[currentIndex];
  }

  int get answeredCount => answers.length;
  int get totalCount => session?.totalQuestions ?? 0;
  bool get isLastQuestion => session != null && currentIndex == session!.questions.length - 1;
  bool get hasAnsweredCurrent => currentQuestion != null && answers.containsKey(currentQuestion!.id);
}

class ExamNotifier extends StateNotifier<ExamState> {
  final _api = ApiClient.instance;

  ExamNotifier() : super(const ExamState());

  Future<bool> startExam({required String examType, int? ticketId}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.startExam(examType: examType, ticketId: ticketId);
      if (res['success'] == true) {
        final session = ExamSessionModel.fromJson(res['data']);
        state = ExamState(session: session);
        return true;
      }
      state = state.copyWith(isLoading: false, error: res['message']);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void selectAnswer(int questionId, int optionIndex) {
    final newAnswers = Map<int, int>.from(state.answers);
    newAnswers[questionId] = optionIndex;
    state = state.copyWith(answers: newAnswers);
  }

  void goToNext() {
    if (state.session != null && state.currentIndex < state.session!.questions.length - 1) {
      state = state.copyWith(currentIndex: state.currentIndex + 1);
    }
  }

  void goToPrevious() {
    if (state.currentIndex > 0) {
      state = state.copyWith(currentIndex: state.currentIndex - 1);
    }
  }

  void goToQuestion(int index) {
    state = state.copyWith(currentIndex: index);
  }

  void incrementTime() {
    state = state.copyWith(secondsElapsed: state.secondsElapsed + 1);
  }

  Future<ExamResultModel?> submitExam() async {
    if (state.session == null) return null;
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final answers = state.session!.questions.map((q) => {
        'question_id': q.id,
        'selected_option': state.answers[q.id] ?? -1,
      }).where((a) => a['selected_option'] != -1).toList();

      final res = await _api.submitExam(
        examSessionId: state.session!.examSessionId,
        answers: answers.cast<Map<String, dynamic>>(),
        timeSpent: state.secondsElapsed,
      );

      if (res['success'] == true) {
        final result = ExamResultModel.fromJson(res['data']);
        state = state.copyWith(result: result, isSubmitting: false);
        return result;
      }
      state = state.copyWith(isSubmitting: false, error: res['message']);
      return null;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
      return null;
    }
  }

  void reset() {
    state = const ExamState();
  }
}

final examProvider = StateNotifierProvider<ExamNotifier, ExamState>(
  (ref) => ExamNotifier(),
);

// Statistics
final examStatisticsProvider = FutureProvider<ExamStatisticsModel?>((ref) async {
  final res = await ApiClient.instance.getExamStatistics();
  if (res['success'] == true) return ExamStatisticsModel.fromJson(res['data']);
  return null;
});
