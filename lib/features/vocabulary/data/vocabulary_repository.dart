import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/vocabulary_models.dart';

class VocabularyRepository {
  final ApiClient _apiClient;

  VocabularyRepository(this._apiClient);

  Future<DailyVocabularyData> fetchDailyWords() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/vocabulary/daily');
    return DailyVocabularyData.fromJson(resp.data!);
  }

  Future<DictionarySearchResult> searchDictionary(String query) async {
    final resp = await _apiClient.get<Map<String, dynamic>>(
      '/dictionary/search',
      queryParameters: {'q': query},
    );
    return DictionarySearchResult.fromJson(resp.data!);
  }

  Future<List<String>> fetchSuggestions(String query) async {
    final resp = await _apiClient.get<List<dynamic>>(
      '/dictionary/suggestions',
      queryParameters: {'q': query},
    );
    return List<String>.from(resp.data ?? []);
  }

  Future<List<String>> fetchSearchHistory() async {
    final resp = await _apiClient.get<List<dynamic>>('/vocabulary/history');
    return List<String>.from(resp.data ?? []);
  }

  Future<VocabularyEntry> fetchWordDetail(String wordId) async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/vocabulary/$wordId');
    return VocabularyEntry.fromJson(resp.data!);
  }

  Future<List<VocabularyEntry>> fetchSavedWords() async {
    final resp =
        await _apiClient.get<List<dynamic>>('/vocabulary/bookmarks');
    return (resp.data ?? [])
        .map((e) => VocabularyEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> setBookmark(
    String wordId, {
    required bool bookmarked,
    bool? difficult,
  }) async {
    await _apiClient.post<Map<String, dynamic>>(
      '/vocabulary/bookmark',
      data: {
        'word_id': wordId,
        'bookmarked': bookmarked,
        if (difficult != null) 'difficult': difficult,
      },
    );
  }

  Future<void> markLearned(
    String wordId, {
    required bool learned,
    bool? difficult,
  }) async {
    await _apiClient.post<Map<String, dynamic>>(
      '/vocabulary/learn',
      data: {
        'word_id': wordId,
        'learned': learned,
        if (difficult != null) 'difficult': difficult,
      },
    );
  }
}

final vocabularyRepositoryProvider = Provider<VocabularyRepository>((ref) {
  return VocabularyRepository(ref.watch(apiClientProvider));
});
