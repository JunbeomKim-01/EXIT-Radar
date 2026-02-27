import 'package:flutter/foundation.dart';

class NavigationController extends ChangeNotifier {
  int _index = 0;
  Map<String, dynamic>? _tabContext;

  int get index => _index;
  Map<String, dynamic>? get tabContext => _tabContext;

  void navigate(int nextIndex, [Map<String, dynamic>? context]) {
    _index = nextIndex;
    _tabContext = context;
    notifyListeners();
  }
}
