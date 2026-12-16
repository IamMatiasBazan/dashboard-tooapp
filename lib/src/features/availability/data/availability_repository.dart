import '../models/admin_provider_availability.dart';
import 'availability_remote_data_source.dart';

class AvailabilityRepository {
  const AvailabilityRepository(this._remote);
  final AvailabilityRemoteDataSource _remote;

  Future<AdminProviderAvailability> get(String providerProfileId) =>
      _remote.get(providerProfileId);
}
