import 'package:flutter/material.dart';

import 'app.dart';
import 'services/data_source.dart';
import 'services/fake_data_source.dart';
import 'services/api_data_source.dart';
import 'services/repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Default: fake data (no API integration).
  const useFake = bool.fromEnvironment('USE_FAKE_DATA', defaultValue: true);

  final RadarDataSource dataSource = useFake
      ? FakeRadarDataSource()
      : const ApiRadarDataSource(
          baseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000'),
        );

  final repo = RadarRepository(dataSource);

  runApp(ExitRadarApp(repository: repo));
}
