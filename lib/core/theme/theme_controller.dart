import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'palettes.dart';

/// Holds every user-customisable appearance setting and persists it.
class ThemeController extends ChangeNotifier {
  ThemeController(this._prefs) {
    final stored = _prefs?.getInt(_kAccent);
    _accent = stored != null ? Color(stored) : Palettes.defaultAccent.color;
    _canvas = Palettes.canvasById(_prefs?.getString(_kCanvas));
    _mode = ThemeMode.values[(_prefs?.getInt(_kMode) ?? 1).clamp(0, 2)];
    _showChecker = _prefs?.getBool(_kChecker) ?? true;
  }

  static const _kAccent = 'gs.accent';
  static const _kCanvas = 'gs.canvas';
  static const _kMode = 'gs.mode';
  static const _kChecker = 'gs.checker';

  final SharedPreferences? _prefs;

  late Color _accent;
  late CanvasTone _canvas;
  late ThemeMode _mode;
  late bool _showChecker;

  Color get accent => _accent;
  CanvasTone get canvas => _canvas;
  ThemeMode get mode => _mode;
  bool get showChecker => _showChecker;

  /// The preset matching the current accent, if any.
  AccentPreset? get activePreset {
    for (final p in Palettes.accents) {
      if (p.color.toArgbInt() == _accent.toArgbInt()) return p;
    }
    return null;
  }

  void setAccent(Color color) {
    if (color.toArgbInt() == _accent.toArgbInt()) return;
    _accent = color;
    _prefs?.setInt(_kAccent, color.toArgbInt());
    notifyListeners();
  }

  void setCanvas(CanvasTone tone) {
    _canvas = tone;
    _prefs?.setString(_kCanvas, tone.id);
    notifyListeners();
  }

  void setMode(ThemeMode mode) {
    _mode = mode;
    _prefs?.setInt(_kMode, mode.index);
    notifyListeners();
  }

  void setShowChecker(bool value) {
    _showChecker = value;
    _prefs?.setBool(_kChecker, value);
    notifyListeners();
  }

  void reset() {
    _accent = Palettes.defaultAccent.color;
    _canvas = Palettes.defaultCanvas;
    _mode = ThemeMode.light;
    _showChecker = true;
    for (final k in [_kAccent, _kCanvas, _kMode, _kChecker]) {
      _prefs?.remove(k);
    }
    notifyListeners();
  }
}
