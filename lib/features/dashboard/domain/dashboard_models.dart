class DailyActivityPoint {
  final String day;
  final int wordsLearned;
  final int minutesPracticed;

  const DailyActivityPoint({
    required this.day,
    required this.wordsLearned,
    required this.minutesPracticed,
  });

  factory DailyActivityPoint.fromJson(Map<String, dynamic> json) {
    return DailyActivityPoint(
      day: json['day'] as String? ?? '',
      wordsLearned: json['words_learned'] as int? ?? 0,
      minutesPracticed: json['minutes_practiced'] as int? ?? 0,
    );
  }
}

class DashboardSummary {
  final String welcomeMessage;
  final String displayName;
  final String learningLevel;
  final String preferredLanguage;
  final int dailyGoalMinutes;
  final int todayVocabLearned;
  final int todayVocabTotal;
  final int speakingPracticeCompleted;
  final int dailyStreak;
  final int totalWordsLearned;
  final int xpPoints;
  final double pronunciationScoreAvg;
  final List<DailyActivityPoint> weeklyActivity;
  final int challengeDay;
  final int challengeTotalDays;

  const DashboardSummary({
    required this.welcomeMessage,
    required this.displayName,
    required this.learningLevel,
    required this.preferredLanguage,
    required this.dailyGoalMinutes,
    required this.todayVocabLearned,
    required this.todayVocabTotal,
    required this.speakingPracticeCompleted,
    required this.dailyStreak,
    required this.totalWordsLearned,
    required this.xpPoints,
    required this.pronunciationScoreAvg,
    required this.weeklyActivity,
    required this.challengeDay,
    this.challengeTotalDays = 30,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      welcomeMessage: json['welcome_message'] as String? ?? '',
      displayName: json['display_name'] as String? ?? 'Learner',
      learningLevel: json['learning_level'] as String? ?? 'beginner',
      preferredLanguage: json['preferred_language'] as String? ?? 'en',
      dailyGoalMinutes: json['daily_goal_minutes'] as int? ?? 15,
      todayVocabLearned: json['today_vocab_learned'] as int? ?? 0,
      todayVocabTotal: json['today_vocab_total'] as int? ?? 10,
      speakingPracticeCompleted:
          json['speaking_practice_completed'] as int? ?? 0,
      dailyStreak: json['daily_streak'] as int? ?? 0,
      totalWordsLearned: json['total_words_learned'] as int? ?? 0,
      xpPoints: json['xp_points'] as int? ?? 0,
      pronunciationScoreAvg:
          (json['pronunciation_score_avg'] as num?)?.toDouble() ?? 0.0,
      weeklyActivity: (json['weekly_activity'] as List<dynamic>? ?? [])
          .map((e) => DailyActivityPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      challengeDay: json['challenge_day'] as int? ?? 1,
      challengeTotalDays: json['challenge_total_days'] as int? ?? 30,
    );
  }
}
