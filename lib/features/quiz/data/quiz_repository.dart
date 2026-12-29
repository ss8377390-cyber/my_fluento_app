import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/quiz_models.dart';

class QuizRepository {
  final ApiClient _apiClient;

  QuizRepository(this._apiClient);

  Future<DailyQuizData> fetchDailyQuiz() async {
    final resp = await _apiClient.get<Map<String, dynamic>>('/quiz/daily');
    return DailyQuizData.fromJson(resp.data!);
  }

  Future<DailyQuizData> buildRetryQuiz(List<String> questionIds) async {
    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/quiz/retry',
      data: {'question_ids': questionIds},
    );
    return DailyQuizData.fromJson(resp.data!);
  }

  Future<QuizSubmitResult> submitQuiz({
    required String quizId,
    required Map<String, int> answers,
  }) async {
    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/quiz/submit',
      data: {
        'quiz_id': quizId,
        'answers': answers.entries
            .map((e) => {'question_id': e.key, 'selected_index': e.value})
            .toList(),
      },
    );
    return QuizSubmitResult.fromJson(resp.data!);
  }

  Future<List<QuizAttemptSummary>> fetchHistory() async {
    final resp = await _apiClient.get<List<dynamic>>('/quiz/history');
    return (resp.data ?? [])
        .map((e) => QuizAttemptSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository(ref.watch(apiClientProvider));
});

final quizHistoryProvider = FutureProvider<List<QuizAttemptSummary>>((ref) async {
  return ref.watch(quizRepositoryProvider).fetchHistory();
});
