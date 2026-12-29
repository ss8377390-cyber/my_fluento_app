class ExampleSentence {
  final String sentence;
  final String sentenceTa;
  final String audioUrl;

  const ExampleSentence({
    required this.sentence,
    this.sentenceTa = '',
    this.audioUrl = '',
  });

  factory ExampleSentence.fromJson(Map<String, dynamic> json) {
    return ExampleSentence(
      sentence: json['sentence'] as String? ?? '',
      sentenceTa: json['sentence_ta'] as String? ?? '',
      audioUrl: json['audio_url'] as String? ?? '',
    );
  }
}

class VocabularyEntry {
  final String wordId;
  final String word;
  final String englishMeaning;
  final String tamilMeaning;
  final String partOfSpeech;
  final String phonetic;
  final String audioUrl;
  final List<ExampleSentence> exampleSentences;
  final List<String> synonyms;
  final List<String> antonyms;
  final String difficultyLevel;
  final List<String> relatedWords;
  final bool bookmarked;
  final bool learned;
  final bool difficult;

  const VocabularyEntry({
    required this.wordId,
    required this.word,
    required this.englishMeaning,
    required this.tamilMeaning,
    required this.partOfSpeech,
    required this.phonetic,
    this.audioUrl = '',
    this.exampleSentences = const [],
    this.synonyms = const [],
    this.antonyms = const [],
    this.difficultyLevel = 'beginner',
    this.relatedWords = const [],
    this.bookmarked = false,
    this.learned = false,
    this.difficult = false,
  });

  VocabularyEntry copyWith({
    bool? bookmarked,
    bool? learned,
    bool? difficult,
  }) {
    return VocabularyEntry(
      wordId: wordId,
      word: word,
      englishMeaning: englishMeaning,
      tamilMeaning: tamilMeaning,
      partOfSpeech: partOfSpeech,
      phonetic: phonetic,
      audioUrl: audioUrl,
      exampleSentences: exampleSentences,
      synonyms: synonyms,
      antonyms: antonyms,
      difficultyLevel: difficultyLevel,
      relatedWords: relatedWords,
      bookmarked: bookmarked ?? this.bookmarked,
      learned: learned ?? this.learned,
      difficult: difficult ?? this.difficult,
    );
  }

  factory VocabularyEntry.fromJson(Map<String, dynamic> json) {
    return VocabularyEntry(
      wordId: json['word_id'] as String? ?? '',
      word: json['word'] as String? ?? '',
      englishMeaning: json['english_meaning'] as String? ?? '',
      tamilMeaning: json['tamil_meaning'] as String? ?? '',
      partOfSpeech: json['part_of_speech'] as String? ?? '',
      phonetic: json['phonetic'] as String? ?? '',
      audioUrl: json['audio_url'] as String? ?? '',
      exampleSentences: (json['example_sentences'] as List<dynamic>? ?? [])
          .map((e) => ExampleSentence.fromJson(e as Map<String, dynamic>))
          .toList(),
      synonyms: List<String>.from(json['synonyms'] as List? ?? []),
      antonyms: List<String>.from(json['antonyms'] as List? ?? []),
      difficultyLevel: json['difficulty_level'] as String? ?? 'beginner',
      relatedWords: List<String>.from(json['related_words'] as List? ?? []),
      bookmarked: json['bookmarked'] as bool? ?? false,
      learned: json['learned'] as bool? ?? false,
      difficult: json['difficult'] as bool? ?? false,
    );
  }
}

class DailyVocabularyData {
  final String date;
  final List<VocabularyEntry> words;
  final int learnedCount;
  final int totalCount;

  const DailyVocabularyData({
    required this.date,
    required this.words,
    required this.learnedCount,
    required this.totalCount,
  });

  factory DailyVocabularyData.fromJson(Map<String, dynamic> json) {
    return DailyVocabularyData(
      date: json['date'] as String? ?? '',
      words: (json['words'] as List<dynamic>? ?? [])
          .map((e) => VocabularyEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      learnedCount: json['learned_count'] as int? ?? 0,
      totalCount: json['total_count'] as int? ?? 0,
    );
  }
}

class DictionarySearchResult {
  final String query;
  final List<VocabularyEntry> results;
  final List<String> suggestions;

  const DictionarySearchResult({
    required this.query,
    required this.results,
    this.suggestions = const [],
  });

  factory DictionarySearchResult.fromJson(Map<String, dynamic> json) {
    return DictionarySearchResult(
      query: json['query'] as String? ?? '',
      results: (json['results'] as List<dynamic>? ?? [])
          .map((e) => VocabularyEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      suggestions: List<String>.from(json['suggestions'] as List? ?? []),
    );
  }
}
