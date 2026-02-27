import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'services/repository.dart';
import 'views/main_screen.dart';

class ExitRadarApp extends StatelessWidget {
  final RadarRepository repository;

  const ExitRadarApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EXIT Radar',
      debugShowCheckedModeBanner: false,
      theme: buildExitRadarTheme(),
      home: MainScreen(repository: repository),
    );
  }
}
