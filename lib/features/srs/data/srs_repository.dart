import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/srs_models.dart';

class SRSRepository {
  final ApiClient _apiClient;

  SRSRepository(this._apiClient);

  Future<SRSDueData> fetchDueQueue() async {
    final resp =
        await _apiClient.get<Map<String, dynamic>>('/vocabulary/srs/due');
    return SRSDueData.fromJson(resp.data!);
  }

  Future<void> submitReview(String wordId, int quality) async {
    await _apiClient.post<Map<String, dynamic>>(
      '/vocabulary/srs/review',
      data: {'word_id': wordId, 'quality': quality},
    );
  }
}

final srsRepositoryProvider = Provider<SRSRepository>((ref) {
  return SRSRepository(ref.watch(apiClientProvider));
});

final srsDueProvider = FutureProvider<SRSDueData>((ref) async {
  return ref.watch(srsRepositoryProvider).fetchDueQueue();
});
