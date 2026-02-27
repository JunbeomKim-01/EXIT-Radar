import '../models/home_response.dart';
import '../models/signal_item.dart';
import 'data_source.dart';

/// Repository:
/// Controllers depend on this, not on concrete datasource classes.
class RadarRepository {
  final RadarDataSource _ds;
  const RadarRepository(this._ds);

  Future<HomeResponse> getHome() => _ds.fetchHome();
  Future<List<SignalItem>> getSignals({int limit = 50}) => _ds.fetchSignals(limit: limit);
}
