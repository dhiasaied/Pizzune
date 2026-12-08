import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/palette.dart';

/// Owns the user's appearance choices and persists them between launches.
class ThemeController extends ChangeNotifier {
  ThemeController(this._prefs) {
    final stored = _prefs.getInt(_kAccent);
    _accent = stored != null ? Color(stored) : Palette.saffron;
    _brightness = _prefs.getBool(_kLight) == true ? Brightness.light : Brightness.dark;
    final toneIndex = _prefs.getInt(_kTone) ?? 0;
    _tone = SurfaceTone.values[toneIndex.clamp(0, SurfaceTone.values.length - 1)];
    _rebuild();
  }

  static const _kAccent = 'theme.accent';
  static const _kLight = 'theme.light';
  static const _kTone = 'theme.tone';

  final SharedPreferences _prefs;

  late Color _accent;
  late Brightness _brightness;
  late SurfaceTone _tone;
  late ThemeData _theme;

  Color get accent => _accent;
  Brightness get brightness => _brightness;
  bool get isDark => _brightness == Brightness.dark;
  SurfaceTone get tone => _tone;
  ThemeData get theme => _theme;

  void setAccent(Color color, {bool persist = true}) {
    if (color == _accent) return;
    _accent = color;
    _rebuild();
    if (persist) _prefs.setInt(_kAccent, color.argb32);
  }

  /// Call when a continuous gesture (e.g. a hue slider drag) ends.
  void commitAccent() => _prefs.setInt(_kAccent, _accent.argb32);

  void setDark(bool dark) {
    _brightness = dark ? Brightness.dark : Brightness.light;
    _prefs.setBool(_kLight, !dark);
    _rebuild();
  }

  void setTone(SurfaceTone tone) {
    _tone = tone;
    _prefs.setInt(_kTone, tone.index);
    _rebuild();
  }

  void reset() {
    _accent = Palette.saffron;
    _brightness = Brightness.dark;
    _tone = SurfaceTone.midnight;
    _prefs
      ..remove(_kAccent)
      ..remove(_kLight)
      ..remove(_kTone);
    _rebuild();
  }

  void _rebuild() {
    _theme = AppTheme.build(accent: _accent, brightness: _brightness, tone: _tone);
    notifyListeners();
  }
}
