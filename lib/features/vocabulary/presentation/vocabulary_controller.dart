import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vocabulary_repository.dart';
import '../domain/vocabulary_models.dart';

final dailyVocabularyProvider =
    FutureProvider<DailyVocabularyData>((ref) async {
  return ref.watch(vocabularyRepositoryProvider).fetchDailyWords();
});

final savedVocabularyProvider =
    FutureProvider<List<VocabularyEntry>>((ref) async {
  return ref.watch(vocabularyRepositoryProvider).fetchSavedWords();
});

final searchHistoryProvider = FutureProvider<List<String>>((ref) async {
  return ref.watch(vocabularyRepositoryProvider).fetchSearchHistory();
});

final wordDetailProvider =
    FutureProvider.family<VocabularyEntry, String>((ref, wordId) async {
  return ref.watch(vocabularyRepositoryProvider).fetchWordDetail(wordId);
});
