import '../../../features/tickets/models/ticket_model.dart';

class ExamSessionModel {
  final int examSessionId;
  final String examType;
  final int totalQuestions;
  final int? timeLimit;
  final List<QuestionModel> questions;

  const ExamSessionModel({
    required this.examSessionId,
    required this.examType,
    required this.totalQuestions,
    this.timeLimit,
    required this.questions,
  });

  factory ExamSessionModel.fromJson(Map<String, dynamic> json) => ExamSessionModel(
    examSessionId: json['exam_session_id'],
    examType: json['exam_type'] ?? 'practice',
    totalQuestions: json['total_questions'] ?? 0,
    timeLimit: json['time_limit'],
    questions: (json['questions'] as List? ?? [])
        .map((q) => QuestionModel.fromJson(q))
        .toList(),
  );
}

class ExamResultModel {
  final int examResultId;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int skippedAnswers;
  final double scorePercent;
  final bool passed;
  final int timeSpent;
  final double passThreshold;

  const ExamResultModel({
    required this.examResultId,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.skippedAnswers,
    required this.scorePercent,
    required this.passed,
    required this.timeSpent,
    required this.passThreshold,
  });

  factory ExamResultModel.fromJson(Map<String, dynamic> json) => ExamResultModel(
    examResultId: json['exam_result_id'] ?? 0,
    totalQuestions: json['total_questions'] ?? 0,
    correctAnswers: json['correct_answers'] ?? 0,
    wrongAnswers: json['wrong_answers'] ?? 0,
    skippedAnswers: json['skipped_answers'] ?? 0,
    scorePercent: (json['score_percent'] ?? 0).toDouble(),
    passed: json['passed'] ?? false,
    timeSpent: json['time_spent'] ?? 0,
    passThreshold: (json['pass_threshold'] ?? 85).toDouble(),
  );
}

class ExamStatisticsModel {
  final int totalExams;
  final int passedExams;
  final int failedExams;
  final double passRate;
  final double avgScore;
  final double bestScore;
  final int totalTime;

  const ExamStatisticsModel({
    required this.totalExams,
    required this.passedExams,
    required this.failedExams,
    required this.passRate,
    required this.avgScore,
    required this.bestScore,
    required this.totalTime,
  });

  factory ExamStatisticsModel.fromJson(Map<String, dynamic> json) => ExamStatisticsModel(
    totalExams: json['total_exams'] ?? 0,
    passedExams: json['passed_exams'] ?? 0,
    failedExams: json['failed_exams'] ?? 0,
    passRate: (json['pass_rate'] ?? 0).toDouble(),
    avgScore: (json['avg_score'] ?? 0).toDouble(),
    bestScore: (json['best_score'] ?? 0).toDouble(),
    totalTime: json['total_time'] ?? 0,
  );
}
