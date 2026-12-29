class ChallengeDayPlan {
  final int day;
  final String title;
  final List<String> vocabWordIds;
  final String pronunciationPhrase;
  final String vocabularyExercise;
  final String speakingPrompt;
  final bool isWeeklyAssessment;
  final bool completed;

  const ChallengeDayPlan({
    required this.day,
    required this.title,
    required this.vocabWordIds,
    required this.pronunciationPhrase,
    required this.vocabularyExercise,
    required this.speakingPrompt,
    required this.isWeeklyAssessment,
    required this.completed,
  });

  factory ChallengeDayPlan.fromJson(Map<String, dynamic> json) {
    return ChallengeDayPlan(
      day: json['day'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      vocabWordIds: List<String>.from(json['vocab_word_ids'] as List? ?? []),
      pronunciationPhrase: json['pronunciation_phrase'] as String? ?? '',
      vocabularyExercise: json['vocabulary_exercise'] as String? ?? '',
      speakingPrompt: json['speaking_prompt'] as String? ?? '',
      isWeeklyAssessment: json['is_weekly_assessment'] as bool? ?? false,
      completed: json['completed'] as bool? ?? false,
    );
  }
}

class Challenge30DaysData {
  final int currentDay;
  final int completedDays;
  final int totalDays;
  final List<ChallengeDayPlan> days;
  final bool completionBadgeEarned;

  const Challenge30DaysData({
    required this.currentDay,
    required this.completedDays,
    required this.totalDays,
    required this.days,
    required this.completionBadgeEarned,
  });

  factory Challenge30DaysData.fromJson(Map<String, dynamic> json) {
    return Challenge30DaysData(
      currentDay: json['current_day'] as int? ?? 1,
      completedDays: json['completed_days'] as int? ?? 0,
      totalDays: json['total_days'] as int? ?? 30,
      days: (json['days'] as List<dynamic>? ?? [])
          .map((e) => ChallengeDayPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      completionBadgeEarned: json['completion_badge_earned'] as bool? ?? false,
    );
  }
}

class ChallengeFinalReport {
  final int daysCompleted;
  final int totalDays;
  final int totalVocabularyLearned;
  final double vocabularyRetentionPercent;
  final double quizAveragePercent;
  final double pronunciationAverageScore;
  final int speakingSessionsCompleted;
  final double consistencyPercent;
  final bool badgeEarned;
  final String summary;

  const ChallengeFinalReport({
    required this.daysCompleted,
    required this.totalDays,
    required this.totalVocabularyLearned,
    required this.vocabularyRetentionPercent,
    required this.quizAveragePercent,
    required this.pronunciationAverageScore,
    required this.speakingSessionsCompleted,
    required this.consistencyPercent,
    required this.badgeEarned,
    required this.summary,
  });

  factory ChallengeFinalReport.fromJson(Map<String, dynamic> json) {
    return ChallengeFinalReport(
      daysCompleted: json['days_completed'] as int? ?? 0,
      totalDays: json['total_days'] as int? ?? 30,
      totalVocabularyLearned: json['total_vocabulary_learned'] as int? ?? 0,
      vocabularyRetentionPercent:
          (json['vocabulary_retention_percent'] as num?)?.toDouble() ?? 0.0,
      quizAveragePercent:
          (json['quiz_average_percent'] as num?)?.toDouble() ?? 0.0,
      pronunciationAverageScore:
          (json['pronunciation_average_score'] as num?)?.toDouble() ?? 0.0,
      speakingSessionsCompleted:
          json['speaking_sessions_completed'] as int? ?? 0,
      consistencyPercent:
          (json['consistency_percent'] as num?)?.toDouble() ?? 0.0,
      badgeEarned: json['badge_earned'] as bool? ?? false,
      summary: json['summary'] as String? ?? '',
    );
  }
}

class AchievementBadge {
  final String badgeId;
  final String title;
  final String description;
  final int xpReward;
  final bool unlocked;

  const AchievementBadge({
    required this.badgeId,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.unlocked,
  });

  factory AchievementBadge.fromJson(Map<String, dynamic> json) {
    return AchievementBadge(
      badgeId: json['badge_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      xpReward: json['xp_reward'] as int? ?? 0,
      unlocked: json['unlocked'] as bool? ?? false,
    );
  }
}
