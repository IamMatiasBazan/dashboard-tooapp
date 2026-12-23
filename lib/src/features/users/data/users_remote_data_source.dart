import '../../../core/network/api_client.dart';
import '../models/admin_user.dart';

class UsersRemoteDataSource {
  const UsersRemoteDataSource(this._api);
  final ApiClient _api;

  Future<List<AdminLocality>> localities() async =>
      (await _api.getList('/localities'))
          .map(AdminLocality.fromJson)
          .toList(growable: false);

  Future<Map<String, Object?>> update(
    String id,
    Map<String, Object?> changes,
    String? csrfToken,
  ) => _api.patchData('/admin/users/$id', body: changes, csrfToken: csrfToken);

  Future<Map<String, Object?>> setActive(
    String id,
    bool isActive,
    String? csrfToken, {
    required String reason,
    required String commandId,
  }) => _api.patchData(
    '/admin/users/$id/account-status',
    body: {
      'isAccountActive': isActive,
      'reason': reason,
      'commandId': commandId,
    },
    csrfToken: csrfToken,
  );
}
