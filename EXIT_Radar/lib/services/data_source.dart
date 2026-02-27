import '../models/home_response.dart';
import '../models/signal_item.dart';

/// DataSource interface
/// - Fake implementation for now
/// - Replace with API implementation later
abstract class RadarDataSource {
  Future<HomeResponse> fetchHome();
  Future<List<SignalItem>> fetchSignals({int limit = 50});
}
