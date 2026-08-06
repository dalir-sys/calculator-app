import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/angle_mode.dart';

/// App-wide settings: theme, language/RTL, and the trig angle mode. Persisted
/// with [SharedPreferences] and exposed to the widget tree via [ChangeNotifier].
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs);

  final SharedPreferences _prefs;

  static const _kTheme = 'settings.themeMode';
  static const _kLocale = 'settings.locale';
  static const _kAngle = 'settings.angleMode';

  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('en');
  AngleMode _angleMode = AngleMode.degrees;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  AngleMode get angleMode => _angleMode;

  static const supportedLocales = [Locale('en'), Locale('fa')];

  void load() {
    switch (_prefs.getString(_kTheme)) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      case 'system':
        _themeMode = ThemeMode.system;
        break;
    }
    final loc = _prefs.getString(_kLocale);
    if (loc != null) _locale = Locale(loc);
    final angle = _prefs.getInt(_kAngle);
    if (angle != null && angle >= 0 && angle < AngleMode.values.length) {
      _angleMode = AngleMode.values[angle];
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_kTheme, mode.name);
  }

  void toggleBrightness() {
    setThemeMode(_themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    await _prefs.setString(_kLocale, locale.languageCode);
  }

  Future<void> setAngleMode(AngleMode mode) async {
    _angleMode = mode;
    notifyListeners();
    await _prefs.setInt(_kAngle, mode.index);
  }

  void cycleAngleMode() {
    final next = AngleMode.values[(_angleMode.index + 1) % AngleMode.values.length];
    setAngleMode(next);
  }
}
