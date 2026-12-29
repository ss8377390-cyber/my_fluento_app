import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/services/recorded_audio.dart';
import '../domain/ai_tutor_models.dart';

class AiTutorRepository {
  final ApiClient _apiClient;

  AiTutorRepository(this._apiClient);

  Future<List<ConversationModeInfo>> fetchModes() async {
    final resp = await _apiClient.get<List<dynamic>>('/ai/modes');
    return (resp.data ?? [])
        .map((e) => ConversationModeInfo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TutorTurnResponse> sendTurn({
    String? sessionId,
    required String mode,
    required String message,
    required List<TutorMessage> history,
    required String preferredLanguage,
  }) async {
    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/ai/conversation',
      data: {
        if (sessionId != null) 'session_id': sessionId,
        'mode': mode,
        'message': message,
        'history': history.map((m) => m.toApiJson()).toList(),
        'preferred_language': preferredLanguage,
      },
    );
    return TutorTurnResponse.fromJson(resp.data!);
  }

  Future<ConversationFeedback> fetchFeedback({
    String? sessionId,
    required String mode,
    required List<TutorMessage> messages,
    required String preferredLanguage,
  }) async {
    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/ai/feedback',
      data: {
        if (sessionId != null) 'session_id': sessionId,
        'mode': mode,
        'messages': messages.map((m) => m.toApiJson()).toList(),
        'preferred_language': preferredLanguage,
      },
    );
    return ConversationFeedback.fromJson(resp.data!);
  }

  Future<String> transcribeVoiceTurn(RecordedAudio audio) async {
    final formData = FormData.fromMap({
      'audio': MultipartFile.fromBytes(
        audio.bytes,
        filename: audio.filename,
      ),
      'language_code': 'en-US',
    });
    final resp = await _apiClient.postMultipart<Map<String, dynamic>>(
      '/speech/transcribe',
      formData: formData,
    );
    return resp.data?['transcript'] as String? ?? '';
  }

  Future<List<OneMinuteTopic>> fetchOneMinuteTopics() async {
    final resp = await _apiClient.get<List<dynamic>>('/speech/one-minute/topics');
    return (resp.data ?? [])
        .map((e) => OneMinuteTopic.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OneMinuteAnalysis> submitOneMinuteSpeech({
    required RecordedAudio audio,
    required String topic,
    required int durationSeconds,
    required String preferredLanguage,
  }) async {
    final formData = FormData.fromMap({
      'audio': MultipartFile.fromBytes(
        audio.bytes,
        filename: audio.filename,
      ),
      'topic': topic,
      'duration_seconds': durationSeconds,
      'preferred_language': preferredLanguage,
    });
    final resp = await _apiClient.postMultipart<Map<String, dynamic>>(
      '/speech/one-minute',
      formData: formData,
    );
    return OneMinuteAnalysis.fromJson(resp.data!);
  }

  Future<List<OneMinuteAnalysis>> fetchOneMinuteHistory() async {
    final resp =
        await _apiClient.get<List<dynamic>>('/speech/one-minute/history');
    return (resp.data ?? [])
        .map((e) => OneMinuteAnalysis.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final aiTutorRepositoryProvider = Provider<AiTutorRepository>((ref) {
  return AiTutorRepository(ref.watch(apiClientProvider));
});

final conversationModesProvider =
    FutureProvider<List<ConversationModeInfo>>((ref) async {
  return ref.watch(aiTutorRepositoryProvider).fetchModes();
});

final oneMinuteTopicsProvider =
    FutureProvider<List<OneMinuteTopic>>((ref) async {
  return ref.watch(aiTutorRepositoryProvider).fetchOneMinuteTopics();
});

final oneMinuteHistoryProvider =
    FutureProvider<List<OneMinuteAnalysis>>((ref) async {
  return ref.watch(aiTutorRepositoryProvider).fetchOneMinuteHistory();
});
