import '../models/admin_locality.dart';
import 'localities_remote_data_source.dart';

class LocalitiesRepository {
  const LocalitiesRepository(this._source);
  final LocalitiesRemoteDataSource _source;
  Future<List<AdminLocality>> list() => _source.list();
}
