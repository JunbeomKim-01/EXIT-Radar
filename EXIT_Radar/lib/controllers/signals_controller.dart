import 'package:flutter/foundation.dart';

import '../models/signal_item.dart';
import '../services/repository.dart';

class SignalsController extends ChangeNotifier {
  final RadarRepository _repo;

  SignalsController(this._repo);

  bool _loading = false;
  String? _error;
  List<SignalItem> _items = const [];

  bool get loading => _loading;
  String? get error => _error;
  List<SignalItem> get items => _items;

  Future<void> load({int limit = 100}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repo.getSignals(limit: limit);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh({int limit = 100}) => load(limit: limit);
}
