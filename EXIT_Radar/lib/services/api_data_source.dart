import '../models/home_response.dart';
import '../models/signal_item.dart';
import 'data_source.dart';

/// API datasource stub (NO network integration yet).
/// When backend is ready, implement HTTP calls here and parse to models.
///
/// Keeping the same interface allows a drop-in replacement without touching UI/controllers.
class ApiRadarDataSource implements RadarDataSource {
  final String baseUrl;
  const ApiRadarDataSource({required this.baseUrl});

  @override
  Future<HomeResponse> fetchHome() {
    throw UnimplementedError('TODO: implement fetchHome() with your backend. baseUrl=$baseUrl');
  }

  @override
  Future<List<SignalItem>> fetchSignals({int limit = 50}) {
    throw UnimplementedError('TODO: implement fetchSignals() with your backend. baseUrl=$baseUrl');
  }
}
