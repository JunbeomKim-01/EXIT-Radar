import 'package:flutter/foundation.dart';

import '../models/home_response.dart';
import '../services/repository.dart';

class HomeController extends ChangeNotifier {
  final RadarRepository _repo;

  HomeController(this._repo);

  bool _loading = false;
  String? _error;
  HomeResponse? _data;

  bool get loading => _loading;
  String? get error => _error;
  HomeResponse? get data => _data;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final home = await _repo.getHome();
      _data = home;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();
}
