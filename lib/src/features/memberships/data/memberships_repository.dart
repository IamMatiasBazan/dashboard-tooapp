import '../models/admin_membership.dart';
import 'memberships_remote_data_source.dart';

class MembershipsRepository {
  const MembershipsRepository(this._remote);
  final MembershipsRemoteDataSource _remote;

  Future<AdminMembershipData> load({required bool includeArchived}) =>
      _remote.load(includeArchived: includeArchived);
  Future<AdminMembershipTier> update(
    String id, {
    required String? description,
    required int price,
    String? csrfToken,
  }) => _remote.update(
    id,
    description: description,
    price: price,
    csrfToken: csrfToken,
  );
}
