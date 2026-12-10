import '../../../core/network/api_client.dart';
import '../models/admin_membership.dart';

class MembershipsRemoteDataSource {
  MembershipsRemoteDataSource(ApiClient api) : _api = api;
  final ApiClient _api;

  Future<AdminMembershipData> load({required bool includeArchived}) async {
    final tiers = await _api.getList(
      '/admin/membership-tiers',
      query: {
        'page': 1,
        'limit': 100,
        if (!includeArchived) 'isArchived': 'false',
      },
    );
    return AdminMembershipData(
      tiers: tiers.map(AdminMembershipTier.fromJson).toList(growable: false),
    );
  }

  Future<AdminMembershipTier> update(
    String id, {
    required String? description,
    required int price,
    String? csrfToken,
  }) async => AdminMembershipTier.fromJson(
    await _api.patchData(
      '/admin/membership-tiers/$id',
      body: {'description': description, 'price': price},
      csrfToken: csrfToken,
    ),
  );

}
