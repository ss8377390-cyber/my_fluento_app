class PhonemeAssessment {
  final String phoneme;
  final double accuracyScore;

  const PhonemeAssessment({
    required this.phoneme,
    required this.accuracyScore,
  });

  factory PhonemeAssessment.fromJson(Map<String, dynamic> json) {
    return PhonemeAssessment(
      phoneme: json['phoneme'] as String? ?? '',
      accuracyScore: (json['accuracy_score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class WordAssessment {
  final String word;
  final double accuracyScore;
  final String errorType;
  final List<PhonemeAssessment> phonemes;

  const WordAssessment({
    required this.word,
    required this.accuracyScore,
    this.errorType = 'None',
    this.phonemes = const [],
  });

  factory WordAssessment.fromJson(Map<String, dynamic> json) {
    return WordAssessment(
      word: json['word'] as String? ?? '',
      accuracyScore: (json['accuracy_score'] as num?)?.toDouble() ?? 0.0,
      errorType: json['error_type'] as String? ?? 'None',
      phonemes: (json['phonemes'] as List<dynamic>? ?? [])
          .map((e) => PhonemeAssessment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PronunciationResult {
  final String resultId;
  final String referenceText;
  final String recognizedText;
  final String locale;
  final double overallScore;
  final double accuracyScore;
  final double? fluencyScore;
  final double? completenessScore;
  final double? prosodyScore;
  final List<String> correctlyPronouncedWords;
  final List<String> difficultWords;
  final List<String> incorrectSounds;
  final List<WordAssessment> wordBreakdown;
  final List<String> suggestedCorrections;
  final List<String> practiceRecommendations;
  final String capabilityNote;
  final DateTime createdAt;

  const PronunciationResult({
    required this.resultId,
    required this.referenceText,
    required this.recognizedText,
    required this.locale,
    required this.overallScore,
    required this.accuracyScore,
    this.fluencyScore,
    this.completenessScore,
    this.prosodyScore,
    this.correctlyPronouncedWords = const [],
    this.difficultWords = const [],
    this.incorrectSounds = const [],
    this.wordBreakdown = const [],
    this.suggestedCorrections = const [],
    this.practiceRecommendations = const [],
    this.capabilityNote = '',
    required this.createdAt,
  });

  factory PronunciationResult.fromJson(Map<String, dynamic> json) {
    return PronunciationResult(
      resultId: json['result_id'] as String? ?? '',
      referenceText: json['reference_text'] as String? ?? '',
      recognizedText: json['recognized_text'] as String? ?? '',
      locale: json['locale'] as String? ?? 'en-US',
      overallScore: (json['overall_score'] as num?)?.toDouble() ?? 0.0,
      accuracyScore: (json['accuracy_score'] as num?)?.toDouble() ?? 0.0,
      fluencyScore: (json['fluency_score'] as num?)?.toDouble(),
      completenessScore: (json['completeness_score'] as num?)?.toDouble(),
      prosodyScore: (json['prosody_score'] as num?)?.toDouble(),
      correctlyPronouncedWords:
          List<String>.from(json['correctly_pronounced_words'] as List? ?? []),
      difficultWords:
          List<String>.from(json['difficult_words'] as List? ?? []),
      incorrectSounds:
          List<String>.from(json['incorrect_sounds'] as List? ?? []),
      wordBreakdown: (json['word_breakdown'] as List<dynamic>? ?? [])
          .map((e) => WordAssessment.fromJson(e as Map<String, dynamic>))
          .toList(),
      suggestedCorrections:
          List<String>.from(json['suggested_corrections'] as List? ?? []),
      practiceRecommendations:
          List<String>.from(json['practice_recommendations'] as List? ?? []),
      capabilityNote: json['capability_note'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class SpeechHistoryData {
  final List<PronunciationResult> pronunciationHistory;
  final double averageScore;

  const SpeechHistoryData({
    required this.pronunciationHistory,
    required this.averageScore,
  });

  factory SpeechHistoryData.fromJson(Map<String, dynamic> json) {
    return SpeechHistoryData(
      pronunciationHistory:
          (json['pronunciation_history'] as List<dynamic>? ?? [])
              .map((e) =>
                  PronunciationResult.fromJson(e as Map<String, dynamic>))
              .toList(),
      averageScore: (json['average_score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PronunciationPromptItem {
  final String promptId;
  final String text;
  final String phonetic;
  final String tamilHint;
  final String category;
  final String difficultyLevel;

  const PronunciationPromptItem({
    required this.promptId,
    required this.text,
    this.phonetic = '',
    this.tamilHint = '',
    this.category = 'word',
    this.difficultyLevel = 'beginner',
  });

  factory PronunciationPromptItem.fromJson(Map<String, dynamic> json) {
    return PronunciationPromptItem(
      promptId: json['prompt_id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      phonetic: json['phonetic'] as String? ?? '',
      tamilHint: json['tamil_hint'] as String? ?? '',
      category: json['category'] as String? ?? 'word',
      difficultyLevel: json['difficulty_level'] as String? ?? 'beginner',
    );
  }
}
