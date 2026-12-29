import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/challenge_models.dart';

class ChallengeRepository {
  final ApiClient _apiClient;

  ChallengeRepository(this._apiClient);

  Future<Challenge30DaysData> fetch30Days() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/challenge/30-days');
    return Challenge30DaysData.fromJson(resp.data!);
  }

  Future<Challenge30DaysData> completeDay(int day) async {
    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/challenge/complete',
      data: {'day': day},
    );
    return Challenge30DaysData.fromJson(resp.data!);
  }

  Future<ChallengeFinalReport> fetchReport() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/challenge/progress');
    return ChallengeFinalReport.fromJson(resp.data!);
  }

  Future<List<AchievementBadge>> fetchBadges() async {
    final resp =
        await _apiClient.get<List<dynamic>>('/progress/achievements');
    return (resp.data ?? [])
        .map((e) => AchievementBadge.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final challengeRepositoryProvider = Provider<ChallengeRepository>((ref) {
  return ChallengeRepository(ref.watch(apiClientProvider));
});

final challenge30DaysProvider =
    FutureProvider<Challenge30DaysData>((ref) async {
  return ref.watch(challengeRepositoryProvider).fetch30Days();
});

final challengeReportProvider =
    FutureProvider<ChallengeFinalReport>((ref) async {
  return ref.watch(challengeRepositoryProvider).fetchReport();
});

final achievementsProvider =
    FutureProvider<List<AchievementBadge>>((ref) async {
  return ref.watch(challengeRepositoryProvider).fetchBadges();
});
