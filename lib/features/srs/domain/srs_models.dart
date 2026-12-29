class SRSCardItem {
  final String wordId;
  final String word;
  final String englishMeaning;
  final String tamilMeaning;
  final String phonetic;
  final int intervalDays;
  final int lapses;
  final bool difficult;
  final String status;

  const SRSCardItem({
    required this.wordId,
    required this.word,
    required this.englishMeaning,
    required this.tamilMeaning,
    required this.phonetic,
    required this.intervalDays,
    required this.lapses,
    required this.difficult,
    required this.status,
  });

  factory SRSCardItem.fromJson(Map<String, dynamic> json) {
    return SRSCardItem(
      wordId: json['word_id'] as String? ?? '',
      word: json['word'] as String? ?? '',
      englishMeaning: json['english_meaning'] as String? ?? '',
      tamilMeaning: json['tamil_meaning'] as String? ?? '',
      phonetic: json['phonetic'] as String? ?? '',
      intervalDays: json['interval_days'] as int? ?? 0,
      lapses: json['lapses'] as int? ?? 0,
      difficult: json['difficult'] as bool? ?? false,
      status: json['status'] as String? ?? 'new',
    );
  }
}

class SRSDueData {
  final List<SRSCardItem> dueWords;
  final int totalDue;
  final int masteredCount;
  final int forgottenCount;
  final double retentionPercent;

  const SRSDueData({
    required this.dueWords,
    required this.totalDue,
    required this.masteredCount,
    required this.forgottenCount,
    required this.retentionPercent,
  });

  factory SRSDueData.fromJson(Map<String, dynamic> json) {
    return SRSDueData(
      dueWords: (json['due_words'] as List<dynamic>? ?? [])
          .map((e) => SRSCardItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalDue: json['total_due'] as int? ?? 0,
      masteredCount: json['mastered_count'] as int? ?? 0,
      forgottenCount: json['forgotten_count'] as int? ?? 0,
      retentionPercent: (json['retention_percent'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
