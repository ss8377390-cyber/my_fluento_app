class ConversationModeInfo {
  final String mode;
  final String title;
  final String description;
  final String starterPrompt;

  const ConversationModeInfo({
    required this.mode,
    required this.title,
    required this.description,
    required this.starterPrompt,
  });

  factory ConversationModeInfo.fromJson(Map<String, dynamic> json) {
    return ConversationModeInfo(
      mode: json['mode'] as String? ?? 'daily_conversation',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      starterPrompt: json['starter_prompt'] as String? ?? '',
    );
  }
}

class TutorMessage {
  final String role; // 'user' | 'assistant'
  final String content;
  final String gentleTip;
  final String vocabularySuggestion;
  final String betterSentence;

  const TutorMessage({
    required this.role,
    required this.content,
    this.gentleTip = '',
    this.vocabularySuggestion = '',
    this.betterSentence = '',
  });

  Map<String, dynamic> toApiJson() => {'role': role, 'content': content};
}

class TutorTurnResponse {
  final String sessionId;
  final String reply;
  final String gentleTip;
  final String vocabularySuggestion;
  final String betterSentence;

  const TutorTurnResponse({
    required this.sessionId,
    required this.reply,
    this.gentleTip = '',
    this.vocabularySuggestion = '',
    this.betterSentence = '',
  });

  factory TutorTurnResponse.fromJson(Map<String, dynamic> json) {
    return TutorTurnResponse(
      sessionId: json['session_id'] as String? ?? '',
      reply: json['reply'] as String? ?? '',
      gentleTip: json['gentle_tip'] as String? ?? '',
      vocabularySuggestion: json['vocabulary_suggestion'] as String? ?? '',
      betterSentence: json['better_sentence'] as String? ?? '',
    );
  }
}

class GrammarMistakeItem {
  final String original;
  final String correction;
  final String explanation;

  const GrammarMistakeItem({
    required this.original,
    required this.correction,
    required this.explanation,
  });

  factory GrammarMistakeItem.fromJson(Map<String, dynamic> json) {
    return GrammarMistakeItem(
      original: json['original'] as String? ?? '',
      correction: json['correction'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

class ConversationFeedback {
  final String sessionId;
  final List<GrammarMistakeItem> grammarMistakes;
  final List<String> betterSentences;
  final List<String> newVocabulary;
  final String communicationFeedback;
  final List<String> practiceRecommendations;

  const ConversationFeedback({
    required this.sessionId,
    this.grammarMistakes = const [],
    this.betterSentences = const [],
    this.newVocabulary = const [],
    this.communicationFeedback = '',
    this.practiceRecommendations = const [],
  });

  factory ConversationFeedback.fromJson(Map<String, dynamic> json) {
    return ConversationFeedback(
      sessionId: json['session_id'] as String? ?? '',
      grammarMistakes: (json['grammar_mistakes'] as List<dynamic>? ?? [])
          .map((e) => GrammarMistakeItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      betterSentences:
          List<String>.from(json['better_sentences'] as List? ?? []),
      newVocabulary: List<String>.from(json['new_vocabulary'] as List? ?? []),
      communicationFeedback: json['communication_feedback'] as String? ?? '',
      practiceRecommendations:
          List<String>.from(json['practice_recommendations'] as List? ?? []),
    );
  }
}

class OneMinuteTopic {
  final String topicId;
  final String title;
  final String promptHint;

  const OneMinuteTopic({
    required this.topicId,
    required this.title,
    required this.promptHint,
  });

  factory OneMinuteTopic.fromJson(Map<String, dynamic> json) {
    return OneMinuteTopic(
      topicId: json['topic_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      promptHint: json['prompt_hint'] as String? ?? '',
    );
  }
}

class OneMinuteAnalysis {
  final String sessionId;
  final String topic;
  final String transcript;
  final int durationSeconds;
  final int wordCount;
  final double wordsPerMinute;
  final List<GrammarMistakeItem> grammarMistakes;
  final List<String> vocabularyHighlights;
  final List<String> betterExpressions;
  final List<String> fluencyIndicators;
  final String personalizedFeedback;
  final double? pronunciationScore;
  final DateTime createdAt;

  const OneMinuteAnalysis({
    required this.sessionId,
    required this.topic,
    required this.transcript,
    required this.durationSeconds,
    required this.wordCount,
    required this.wordsPerMinute,
    this.grammarMistakes = const [],
    this.vocabularyHighlights = const [],
    this.betterExpressions = const [],
    this.fluencyIndicators = const [],
    this.personalizedFeedback = '',
    this.pronunciationScore,
    required this.createdAt,
  });

  factory OneMinuteAnalysis.fromJson(Map<String, dynamic> json) {
    return OneMinuteAnalysis(
      sessionId: json['session_id'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      transcript: json['transcript'] as String? ?? '',
      durationSeconds: json['duration_seconds'] as int? ?? 60,
      wordCount: json['word_count'] as int? ?? 0,
      wordsPerMinute: (json['words_per_minute'] as num?)?.toDouble() ?? 0.0,
      grammarMistakes: (json['grammar_mistakes'] as List<dynamic>? ?? [])
          .map((e) => GrammarMistakeItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      vocabularyHighlights:
          List<String>.from(json['vocabulary_highlights'] as List? ?? []),
      betterExpressions:
          List<String>.from(json['better_expressions'] as List? ?? []),
      fluencyIndicators:
          List<String>.from(json['fluency_indicators'] as List? ?? []),
      personalizedFeedback: json['personalized_feedback'] as String? ?? '',
      pronunciationScore: (json['pronunciation_score'] as num?)?.toDouble(),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
