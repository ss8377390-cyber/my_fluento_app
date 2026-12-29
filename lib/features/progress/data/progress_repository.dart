import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/progress_models.dart';

class ProgressRepository {
  final ApiClient _apiClient;

  ProgressRepository(this._apiClient);

  Future<ProgressAnalyticsData> fetchAnalytics() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/progress/analytics');
    return ProgressAnalyticsData.fromJson(resp.data!);
  }

  Future<WeeklyProgressData> fetchWeekly() async {
    final resp = await _apiClient.get<Map<String, dynamic>>('/progress/weekly');
    return WeeklyProgressData.fromJson(resp.data!);
  }

  Future<MonthlyProgressData> fetchMonthly() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/progress/monthly');
    return MonthlyProgressData.fromJson(resp.data!);
  }

  Future<RecommendationsData> fetchRecommendations() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/progress/recommendations');
    return RecommendationsData.fromJson(resp.data!);
  }

  Future<NotificationPrefsData> fetchNotificationPrefs() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/notifications/preferences');
    return NotificationPrefsData.fromJson(resp.data!);
  }

  Future<NotificationPrefsData> updateNotificationPrefs(
      Map<String, dynamic> updates) async {
    final resp = await _apiClient.put<Map<String, dynamic>>(
      '/notifications/preferences',
      data: updates,
    );
    return NotificationPrefsData.fromJson(resp.data!);
  }

  Future<void> registerFcmToken(String token) async {
    await _apiClient.post<Map<String, dynamic>>(
      '/notifications/token',
      data: {'fcm_token': token},
    );
  }

  Future<void> updateUserProfile({String? displayName, String? preferredLanguage}) async {
    await _apiClient.patch<Map<String, dynamic>>(
      '/users/me',
      data: {
        if (displayName != null) 'display_name': displayName,
        if (preferredLanguage != null) 'preferred_language': preferredLanguage,
      },
    );
  }

  Future<void> deleteAccount() async {
    await _apiClient.delete<void>('/users/me');
  }
}

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository(ref.watch(apiClientProvider));
});

final progressAnalyticsProvider =
    FutureProvider<ProgressAnalyticsData>((ref) async {
  return ref.watch(progressRepositoryProvider).fetchAnalytics();
});

final weeklyProgressProvider = FutureProvider<WeeklyProgressData>((ref) async {
  return ref.watch(progressRepositoryProvider).fetchWeekly();
});

final monthlyProgressProvider =
    FutureProvider<MonthlyProgressData>((ref) async {
  return ref.watch(progressRepositoryProvider).fetchMonthly();
});

final recommendationsProvider =
    FutureProvider<RecommendationsData>((ref) async {
  return ref.watch(progressRepositoryProvider).fetchRecommendations();
});

final notificationPrefsProvider =
    FutureProvider<NotificationPrefsData>((ref) async {
  return ref.watch(progressRepositoryProvider).fetchNotificationPrefs();
});
