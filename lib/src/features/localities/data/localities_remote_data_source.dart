import '../../../core/network/api_client.dart';
import '../models/admin_locality.dart';

class LocalitiesRemoteDataSource {
  const LocalitiesRemoteDataSource(this._api);
  final ApiClient _api;
  Future<List<AdminLocality>> list() async =>
      (await _api.getList('/localities'))
          .map(AdminLocality.fromJson)
          .toList(growable: false);
}
