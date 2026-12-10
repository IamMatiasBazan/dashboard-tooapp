import '../../../core/network/api_client.dart';
import '../models/provider_review.dart';

class ProviderReviewsRepository {
  const ProviderReviewsRepository(this._api);
  final ApiClient _api;
  Future<ProviderReviewPage> list({int page = 1, int limit = 100}) async {
    final data = await _api.getData(
      '/admin/provider-reviews',
      query: {'status': 'PENDING', 'page': page, 'limit': limit},
    );
    return ProviderReviewPage(
      items: (data['items'] as List)
          .map(
            (v) => ProviderReviewItem.fromJson(
              Map<String, Object?>.from(v as Map),
            ),
          )
          .toList(),
      total: data['total'] as int,
    );
  }

  Future<ProviderReviewDetail> detail(String id) async =>
      ProviderReviewDetail.fromJson(
        await _api.getData('/admin/provider-reviews/$id'),
      );
  Future<String?> licenseUrl(String id) async {
    final data = await _api.getNullableData('/admin/providers/$id/license');
    return data?['url'] as String?;
  }

  Future<void> decide({
    required String id,
    required String submittedAt,
    required bool approve,
    required String commandId,
    String? reason,
  }) async {
    await _api.postData(
      '/admin/provider-reviews/$id/decision',
      body: {
        'commandId': commandId,
        'expectedStatus': 'PENDING',
        'expectedSubmittedAt': submittedAt,
        'decision': approve ? 'APPROVE' : 'REQUEST_CORRECTIONS',
        if (!approve) 'reason': reason,
      },
    );
  }
}
