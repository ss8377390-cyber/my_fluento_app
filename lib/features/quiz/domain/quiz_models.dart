class QuizQuestion {
  final String questionId;
  final String wordId;
  final String questionType;
  final String prompt;
  final String audioText;
  final List<String> options;

  const QuizQuestion({
    required this.questionId,
    required this.wordId,
    required this.questionType,
    required this.prompt,
    this.audioText = '',
    required this.options,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      questionId: json['question_id'] as String? ?? '',
      wordId: json['word_id'] as String? ?? '',
      questionType: json['question_type'] as String? ?? 'word_meaning',
      prompt: json['prompt'] as String? ?? '',
      audioText: json['audio_text'] as String? ?? '',
      options: List<String>.from(json['options'] as List? ?? []),
    );
  }
}

class DailyQuizData {
  final String quizId;
  final List<QuizQuestion> questions;

  const DailyQuizData({required this.quizId, required this.questions});

  factory DailyQuizData.fromJson(Map<String, dynamic> json) {
    return DailyQuizData(
      quizId: json['quiz_id'] as String? ?? '',
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class QuizQuestionFeedback {
  final String questionId;
  final String prompt;
  final List<String> options;
  final int selectedIndex;
  final int correctIndex;
  final bool isCorrect;
  final String explanation;
  final String explanationTa;

  const QuizQuestionFeedback({
    required this.questionId,
    required this.prompt,
    required this.options,
    required this.selectedIndex,
    required this.correctIndex,
    required this.isCorrect,
    required this.explanation,
    this.explanationTa = '',
  });

  factory QuizQuestionFeedback.fromJson(Map<String, dynamic> json) {
    return QuizQuestionFeedback(
      questionId: json['question_id'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      options: List<String>.from(json['options'] as List? ?? []),
      selectedIndex: json['selected_index'] as int? ?? 0,
      correctIndex: json['correct_index'] as int? ?? 0,
      isCorrect: json['is_correct'] as bool? ?? false,
      explanation: json['explanation'] as String? ?? '',
      explanationTa: json['explanation_ta'] as String? ?? '',
    );
  }
}

class QuizSubmitResult {
  final String attemptId;
  final int score;
  final int total;
  final double accuracyPercent;
  final int xpEarned;
  final List<QuizQuestionFeedback> feedback;
  final List<String> incorrectQuestionIds;
  final List<String> newlyUnlockedBadges;

  const QuizSubmitResult({
    required this.attemptId,
    required this.score,
    required this.total,
    required this.accuracyPercent,
    required this.xpEarned,
    required this.feedback,
    this.incorrectQuestionIds = const [],
    this.newlyUnlockedBadges = const [],
  });

  factory QuizSubmitResult.fromJson(Map<String, dynamic> json) {
    return QuizSubmitResult(
      attemptId: json['attempt_id'] as String? ?? '',
      score: json['score'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
      accuracyPercent: (json['accuracy_percent'] as num?)?.toDouble() ?? 0.0,
      xpEarned: json['xp_earned'] as int? ?? 0,
      feedback: (json['feedback'] as List<dynamic>? ?? [])
          .map((e) => QuizQuestionFeedback.fromJson(e as Map<String, dynamic>))
          .toList(),
      incorrectQuestionIds:
          List<String>.from(json['incorrect_question_ids'] as List? ?? []),
      newlyUnlockedBadges:
          List<String>.from(json['newly_unlocked_badges'] as List? ?? []),
    );
  }
}

class QuizAttemptSummary {
  final String attemptId;
  final int score;
  final int total;
  final double accuracyPercent;
  final DateTime createdAt;

  const QuizAttemptSummary({
    required this.attemptId,
    required this.score,
    required this.total,
    required this.accuracyPercent,
    required this.createdAt,
  });

  factory QuizAttemptSummary.fromJson(Map<String, dynamic> json) {
    return QuizAttemptSummary(
      attemptId: json['attempt_id'] as String? ?? '',
      score: json['score'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
      accuracyPercent: (json['accuracy_percent'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
