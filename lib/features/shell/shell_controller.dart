import 'package:flutter/foundation.dart';

enum AppTab { home, menu, build, orders, studio }

/// Which tab is visible, plus cross-tab requests (e.g. "wrap this recipe").
class ShellController extends ChangeNotifier {
  AppTab _tab = AppTab.home;
  bool _wrapRequested = false;

  AppTab get tab => _tab;

  void goTo(AppTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  /// Ask the builder to wrap whatever is on the board as soon as it is visible.
  void requestWrap() {
    _wrapRequested = true;
    _tab = AppTab.build;
    notifyListeners();
  }

  /// Returns true once per request.
  bool consumeWrapRequest() {
    final r = _wrapRequested;
    _wrapRequested = false;
    return r;
  }
}
