import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/user_models.dart';

class ForgotPasswordResult {
  final String message;
  final String? devResetCode;

  const ForgotPasswordResult({
    required this.message,
    this.devResetCode,
  });
}

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<bool> hasSavedToken() async {
    final token = await _apiClient.getAuthToken();
    return token != null && token.isNotEmpty;
  }

  Future<UserProfile> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'display_name': name.trim(),
        'email': email.trim(),
        'password': password,
        'preferred_language': preferredLanguage,
      },
    );
    final data = response.data!;
    await _apiClient.setAuthToken(data['access_token'] as String?);
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'email': email.trim(),
        'password': password,
      },
    );
    final data = response.data!;
    await _apiClient.setAuthToken(data['access_token'] as String?);
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<ForgotPasswordResult> requestPasswordReset(String email) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/forgot-password',
      data: {'email': email.trim()},
    );
    final data = response.data!;
    return ForgotPasswordResult(
      message: data['message'] as String? ?? 'Reset code generated.',
      devResetCode: data['dev_reset_code'] as String?,
    );
  }

  Future<String> resetPassword({
    required String email,
    required String resetCode,
    required String newPassword,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/reset-password',
      data: {
        'email': email.trim(),
        'reset_code': resetCode.trim(),
        'new_password': newPassword,
      },
    );
    return response.data?['message'] as String? ??
        'Password updated successfully.';
  }

  Future<UserProfile> fetchCurrentProfile() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/users/me');
    return UserProfile.fromJson(response.data!);
  }

  Future<void> savePreferences({
    String? ageGroup,
    required List<String> learningObjectives,
    required String selfReportedProficiency,
    required String preferredLanguage,
    required int dailyLearningMinutes,
    required List<String> communicationDifficulties,
  }) async {
    await _apiClient.put<Map<String, dynamic>>(
      '/users/me/preferences',
      data: {
        'age_group': ageGroup,
        'learning_objectives': learningObjectives,
        'self_reported_proficiency': selfReportedProficiency,
        'preferred_language': preferredLanguage,
        'daily_learning_minutes': dailyLearningMinutes,
        'communication_difficulties': communicationDifficulties,
      },
    );
  }

  Future<List<AssessmentQuestion>> fetchAssessmentQuestions() async {
    final response = await _apiClient.get<List<dynamic>>(
      '/users/assessment/questions',
    );
    return (response.data ?? [])
        .map((item) => AssessmentQuestion.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<LevelAssessmentResult> submitAssessment({
    required Map<String, int> answers,
    required int speakingConfidence,
  }) async {
    final payload = {
      'answers': answers.entries
          .map((e) => {'question_id': e.key, 'selected_index': e.value})
          .toList(),
      'speaking_confidence': speakingConfidence,
    };
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/users/assessment/submit',
      data: payload,
    );
    return LevelAssessmentResult.fromJson(response.data!);
  }

  Future<void> signOut() async {
    await _apiClient.setAuthToken(null);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(apiClient: ref.watch(apiClientProvider));
});
