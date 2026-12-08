import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/catalog.dart';

enum BuildPhase {
  /// Empty board, nothing toasted yet.
  empty,

  /// The toaster is working.
  toasting,

  /// A slice is on the board and can be topped.
  ready,

  /// The paper wrap animation is running / finished.
  wrapped,
}

/// State of the toast currently being built.
class BuilderController extends ChangeNotifier {
  BuilderController({this.toastDuration = const Duration(milliseconds: 1700)});

  static const maxLayers = 8;

  final Duration toastDuration;

  Bread _bread = Catalog.breads.first;
  ToastShade _shade = ToastShade.golden;
  BuildPhase _phase = BuildPhase.empty;
  bool _topSlice = false;
  bool _toastingTop = false;
  final List<Ingredient> _layers = [];
  Ingredient? _lastAdded;
  Timer? _timer;

  /// Bumped on every reset so widgets can replay entrance animations.
  int generation = 0;

  Bread get bread => _bread;
  ToastShade get shade => _shade;
  BuildPhase get phase => _phase;
  bool get topSlice => _topSlice;
  bool get toastingTop => _toastingTop;
  List<Ingredient> get layers => List.unmodifiable(_layers);
  Ingredient? get lastAdded => _lastAdded;

  bool get hasToast => _phase == BuildPhase.ready || _phase == BuildPhase.wrapped || (_phase == BuildPhase.toasting && _toastingTop);
  bool get isToasting => _phase == BuildPhase.toasting;
  bool get canTop => _phase == BuildPhase.ready;
  bool get canWrap => _phase == BuildPhase.ready;
  bool get canAddTopSlice => _phase == BuildPhase.ready && !_topSlice;

  double get total => hasToast ? Catalog.priceOf(_bread, _layers, topSlice: _topSlice) : 0;

  bool contains(Ingredient i) => _layers.any((l) => l.id == i.id);

  /// Short hint shown above the toaster.
  String get toasterHint => switch (_phase) {
        BuildPhase.empty => 'tap to toast',
        BuildPhase.toasting => 'toasting…',
        BuildPhase.ready => _topSlice ? 'all stacked' : 'tap for a top slice',
        BuildPhase.wrapped => 'wrapped!',
      };

  void selectBread(Bread b) {
    if (_phase == BuildPhase.toasting || _phase == BuildPhase.wrapped) return;
    _bread = b;
    notifyListeners();
  }

  void selectShade(ToastShade s) {
    if (_phase == BuildPhase.toasting || _phase == BuildPhase.wrapped) return;
    _shade = s;
    notifyListeners();
  }

  void cycleShade() => selectShade(ToastShade.values[(_shade.index + 1) % ToastShade.values.length]);

  /// Tap on the toaster: first press toasts the base slice, the next one
  /// toasts a top slice.
  void pressToaster() {
    if (_phase == BuildPhase.empty) {
      _startToasting(top: false);
    } else if (canAddTopSlice) {
      _startToasting(top: true);
    }
  }

  void _startToasting({required bool top}) {
    _phase = BuildPhase.toasting;
    _toastingTop = top;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer(toastDuration, () {
      _phase = BuildPhase.ready;
      if (top) _topSlice = true;
      _toastingTop = false;
      notifyListeners();
    });
  }

  /// Adds the ingredient, or removes it if it is already on the toast.
  /// Returns false when the action is not allowed right now.
  bool toggle(Ingredient i) {
    if (!canTop) return false;
    if (contains(i)) {
      remove(i);
      return true;
    }
    if (_layers.length >= maxLayers) return false;
    _layers.add(i);
    _lastAdded = i;
    notifyListeners();
    return true;
  }

  void remove(Ingredient i) {
    if (_phase == BuildPhase.wrapped) return;
    _layers.removeWhere((l) => l.id == i.id);
    if (_lastAdded?.id == i.id) _lastAdded = _layers.isEmpty ? null : _layers.last;
    notifyListeners();
  }

  void removeTopSlice() {
    if (_phase != BuildPhase.ready) return;
    _topSlice = false;
    notifyListeners();
  }

  void undo() {
    if (_phase != BuildPhase.ready) return;
    if (_topSlice) {
      _topSlice = false;
    } else if (_layers.isNotEmpty) {
      _layers.removeLast();
      _lastAdded = _layers.isEmpty ? null : _layers.last;
    }
    notifyListeners();
  }

  void markWrapped() {
    if (!canWrap) return;
    _phase = BuildPhase.wrapped;
    notifyListeners();
  }

  /// Loads a recipe (or a past order) straight onto the board, already toasted.
  void load({required Bread bread, required List<Ingredient> items, required ToastShade shade, bool topSlice = false}) {
    _timer?.cancel();
    _bread = bread;
    _shade = shade;
    _layers
      ..clear()
      ..addAll(items.take(maxLayers));
    _topSlice = topSlice;
    _toastingTop = false;
    _lastAdded = _layers.isEmpty ? null : _layers.last;
    _phase = BuildPhase.ready;
    generation++;
    notifyListeners();
  }

  void reset() {
    _timer?.cancel();
    _layers.clear();
    _topSlice = false;
    _toastingTop = false;
    _lastAdded = null;
    _phase = BuildPhase.empty;
    generation++;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
