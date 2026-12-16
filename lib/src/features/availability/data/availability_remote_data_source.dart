import '../../../core/network/api_client.dart';
import '../models/admin_provider_availability.dart';

class AvailabilityRemoteDataSource {
  AvailabilityRemoteDataSource(this._api);
  final ApiClient _api;

  Future<AdminProviderAvailability> get(String providerProfileId) async =>
      AdminProviderAvailability.fromJson(
        await _api.getData('/admin/providers/$providerProfileId/availability'),
      );
}
