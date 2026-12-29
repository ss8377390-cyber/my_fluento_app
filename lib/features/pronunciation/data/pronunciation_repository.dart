import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/services/recorded_audio.dart';
import '../domain/pronunciation_models.dart';

class PronunciationRepository {
  final ApiClient _apiClient;

  PronunciationRepository(this._apiClient);

  Future<List<PronunciationPromptItem>> fetchPrompts() async {
    final resp = await _apiClient.get<List<dynamic>>('/pronunciation/prompts');
    return (resp.data ?? [])
        .map((e) => PronunciationPromptItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PronunciationResult> submitPronunciation({
    required RecordedAudio audio,
    required String referenceText,
    String locale = 'en-US',
  }) async {
    final formData = FormData.fromMap({
      'audio': MultipartFile.fromBytes(
        audio.bytes,
        filename: audio.filename,
      ),
      'reference_text': referenceText,
      'locale': locale,
    });

    final resp = await _apiClient.postMultipart<Map<String, dynamic>>(
      '/speech/pronunciation',
      formData: formData,
    );
    return PronunciationResult.fromJson(resp.data!);
  }

  Future<SpeechHistoryData> fetchHistory() async {
    final resp = await _apiClient.get<Map<String, dynamic>>('/speech/history');
    return SpeechHistoryData.fromJson(resp.data!);
  }
}

final pronunciationRepositoryProvider =
    Provider<PronunciationRepository>((ref) {
  return PronunciationRepository(ref.watch(apiClientProvider));
});

final pronunciationPromptsProvider =
    FutureProvider<List<PronunciationPromptItem>>((ref) async {
  return ref.watch(pronunciationRepositoryProvider).fetchPrompts();
});

final speechHistoryProvider = FutureProvider<SpeechHistoryData>((ref) async {
  return ref.watch(pronunciationRepositoryProvider).fetchHistory();
});
