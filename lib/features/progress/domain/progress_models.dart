import '../../dashboard/domain/dashboard_models.dart';

class ProgressAnalyticsData {
  final int totalWordsLearned;
  final double vocabularyRetentionPercent;
  final double quizAveragePercent;
  final double pronunciationAverageScore;
  final int speakingPracticeMinutes;
  final int dailyStreak;
  final int xpPoints;
  final List<double> pronunciationScoresHistory;
  final List<double> quizScoresHistory;

  const ProgressAnalyticsData({
    required this.totalWordsLearned,
    required this.vocabularyRetentionPercent,
    required this.quizAveragePercent,
    required this.pronunciationAverageScore,
    required this.speakingPracticeMinutes,
    required this.dailyStreak,
    required this.xpPoints,
    this.pronunciationScoresHistory = const [],
    this.quizScoresHistory = const [],
  });

  factory ProgressAnalyticsData.fromJson(Map<String, dynamic> json) {
    return ProgressAnalyticsData(
      totalWordsLearned: json['total_words_learned'] as int? ?? 0,
      vocabularyRetentionPercent:
          (json['vocabulary_retention_percent'] as num?)?.toDouble() ?? 0.0,
      quizAveragePercent:
          (json['quiz_average_percent'] as num?)?.toDouble() ?? 0.0,
      pronunciationAverageScore:
          (json['pronunciation_average_score'] as num?)?.toDouble() ?? 0.0,
      speakingPracticeMinutes: json['speaking_practice_minutes'] as int? ?? 0,
      dailyStreak: json['daily_streak'] as int? ?? 0,
      xpPoints: json['xp_points'] as int? ?? 0,
      pronunciationScoresHistory:
          (json['pronunciation_scores_history'] as List<dynamic>? ?? [])
              .map((e) => (e as num).toDouble())
              .toList(),
      quizScoresHistory:
          (json['quiz_scores_history'] as List<dynamic>? ?? [])
              .map((e) => (e as num).toDouble())
              .toList(),
    );
  }
}

class LearningRecommendation {
  final String category;
  final String title;
  final String reason;
  final String actionRoute;

  const LearningRecommendation({
    required this.category,
    required this.title,
    required this.reason,
    required this.actionRoute,
  });

  factory LearningRecommendation.fromJson(Map<String, dynamic> json) {
    return LearningRecommendation(
      category: json['category'] as String? ?? 'vocabulary',
      title: json['title'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      actionRoute: json['action_route'] as String? ?? '/home',
    );
  }
}

class RecommendationsData {
  final List<LearningRecommendation> recommendations;
  final String basedOnSummary;

  const RecommendationsData({
    required this.recommendations,
    required this.basedOnSummary,
  });

  factory RecommendationsData.fromJson(Map<String, dynamic> json) {
    return RecommendationsData(
      recommendations: (json['recommendations'] as List<dynamic>? ?? [])
          .map(
              (e) => LearningRecommendation.fromJson(e as Map<String, dynamic>))
          .toList(),
      basedOnSummary: json['based_on_summary'] as String? ?? '',
    );
  }
}

class WeeklyProgressData {
  final List<DailyActivityPoint> days;
  final int totalWords;
  final int totalMinutes;

  const WeeklyProgressData({
    required this.days,
    required this.totalWords,
    required this.totalMinutes,
  });

  factory WeeklyProgressData.fromJson(Map<String, dynamic> json) {
    return WeeklyProgressData(
      days: (json['days'] as List<dynamic>? ?? [])
          .map((e) => DailyActivityPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalWords: json['total_words_this_week'] as int? ?? 0,
      totalMinutes: json['total_minutes_this_week'] as int? ?? 0,
    );
  }
}

class MonthlyProgressData {
  final List<DailyActivityPoint> weeks;
  final int totalWords;
  final int totalMinutes;

  const MonthlyProgressData({
    required this.weeks,
    required this.totalWords,
    required this.totalMinutes,
  });

  factory MonthlyProgressData.fromJson(Map<String, dynamic> json) {
    return MonthlyProgressData(
      weeks: (json['weeks'] as List<dynamic>? ?? [])
          .map((e) => DailyActivityPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalWords: json['total_words_this_month'] as int? ?? 0,
      totalMinutes: json['total_minutes_this_month'] as int? ?? 0,
    );
  }
}

class NotificationPrefsData {
  final bool dailyVocabulary;
  final bool speakingReminders;
  final bool revisionReminders;
  final bool streakReminders;
  final bool weeklyProgress;
  final bool challengeMilestones;
  final String reminderTime;

  const NotificationPrefsData({
    this.dailyVocabulary = true,
    this.speakingReminders = true,
    this.revisionReminders = true,
    this.streakReminders = true,
    this.weeklyProgress = true,
    this.challengeMilestones = true,
    this.reminderTime = '20:00',
  });

  factory NotificationPrefsData.fromJson(Map<String, dynamic> json) {
    return NotificationPrefsData(
      dailyVocabulary: json['daily_vocabulary'] as bool? ?? true,
      speakingReminders: json['speaking_reminders'] as bool? ?? true,
      revisionReminders: json['revision_reminders'] as bool? ?? true,
      streakReminders: json['streak_reminders'] as bool? ?? true,
      weeklyProgress: json['weekly_progress'] as bool? ?? true,
      challengeMilestones: json['challenge_milestones'] as bool? ?? true,
      reminderTime: json['reminder_time'] as String? ?? '20:00',
    );
  }
}
