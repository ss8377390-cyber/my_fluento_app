class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String photoUrl;
  final bool emailVerified;
  final String preferredLanguage;
  final String learningLevel;
  final bool onboardingCompleted;
  final bool assessmentCompleted;
  final int xpPoints;
  final int currentStreak;
  final int totalWordsLearned;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl = '',
    this.emailVerified = false,
    this.preferredLanguage = 'en',
    this.learningLevel = 'beginner',
    this.onboardingCompleted = false,
    this.assessmentCompleted = false,
    this.xpPoints = 0,
    this.currentStreak = 0,
    this.totalWordsLearned = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['display_name'] as String? ?? 'Learner',
      photoUrl: json['photo_url'] as String? ?? '',
      emailVerified: json['email_verified'] as bool? ?? false,
      preferredLanguage: json['preferred_language'] as String? ?? 'en',
      learningLevel: json['learning_level'] as String? ?? 'beginner',
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      assessmentCompleted: json['assessment_completed'] as bool? ?? false,
      xpPoints: json['xp_points'] as int? ?? 0,
      currentStreak: json['current_streak'] as int? ?? 0,
      totalWordsLearned: json['total_words_learned'] as int? ?? 0,
    );
  }
}

class AssessmentQuestion {
  final String id;
  final String category;
  final String difficulty;
  final String prompt;
  final String promptTa;
  final List<String> options;

  const AssessmentQuestion({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.prompt,
    required this.promptTa,
    required this.options,
  });

  factory AssessmentQuestion.fromJson(Map<String, dynamic> json) {
    return AssessmentQuestion(
      id: json['id'] as String,
      category: json['category'] as String? ?? 'vocabulary',
      difficulty: json['difficulty'] as String? ?? 'beginner',
      prompt: json['prompt'] as String,
      promptTa: json['prompt_ta'] as String? ?? '',
      options: List<String>.from(json['options'] as List),
    );
  }
}

class LevelAssessmentResult {
  final String assignedLevel;
  final int score;
  final int totalQuestions;
  final double accuracyPercent;
  final String summary;
  final String summaryTa;
  final String disclaimer;

  const LevelAssessmentResult({
    required this.assignedLevel,
    required this.score,
    required this.totalQuestions,
    required this.accuracyPercent,
    required this.summary,
    required this.summaryTa,
    required this.disclaimer,
  });

  factory LevelAssessmentResult.fromJson(Map<String, dynamic> json) {
    return LevelAssessmentResult(
      assignedLevel: json['assigned_level'] as String? ?? 'beginner',
      score: json['score'] as int? ?? 0,
      totalQuestions: json['total_questions'] as int? ?? 10,
      accuracyPercent: (json['accuracy_percent'] as num?)?.toDouble() ?? 0.0,
      summary: json['summary'] as String? ?? '',
      summaryTa: json['summary_ta'] as String? ?? '',
      disclaimer: json['disclaimer'] as String? ?? '',
    );
  }
}
