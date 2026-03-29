// lib/providers/settings_provider.dart

import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  String _weightUnit = 'kg';
  int _restTimerDuration = 90;
  bool _onboardingComplete = false;
  bool _autoStartRestTimer = true;

  ThemeMode get themeMode => _themeMode;
  String get weightUnit => _weightUnit;
  int get restTimerDuration => _restTimerDuration;
  bool get onboardingComplete => _onboardingComplete;
  bool get autoStartRestTimer => _autoStartRestTimer;

  void init() {
    final mode = HiveService.themeMode;
    _themeMode = mode == 'light' ? ThemeMode.light : mode == 'system' ? ThemeMode.system : ThemeMode.dark;
    _weightUnit = HiveService.weightUnit;
    _restTimerDuration = HiveService.restTimerDuration;
    _onboardingComplete = HiveService.onboardingComplete;
    _autoStartRestTimer = HiveService.autoStartRestTimer;
    notifyListeners();
  }

  /// Convert weight from internal kg to display unit
  double displayWeight(double kg) {
    if (_weightUnit == 'lbs') return kg * 2.20462;
    return kg;
  }

  /// Convert weight from display unit to internal kg
  double toKg(double display) {
    if (_weightUnit == 'lbs') return display / 2.20462;
    return display;
  }

  String get weightLabel => _weightUnit;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final str = mode == ThemeMode.light ? 'light' : mode == ThemeMode.system ? 'system' : 'dark';
    await HiveService.setThemeMode(str);
    notifyListeners();
  }

  Future<void> setWeightUnit(String unit) async {
    _weightUnit = unit;
    await HiveService.setWeightUnit(unit);
    notifyListeners();
  }

  Future<void> setRestTimerDuration(int seconds) async {
    _restTimerDuration = seconds;
    await HiveService.setRestTimerDuration(seconds);
    notifyListeners();
  }

  Future<void> setAutoStartRestTimer(bool v) async {
    _autoStartRestTimer = v;
    await HiveService.setAutoStartRestTimer(v);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    await HiveService.setOnboardingComplete(true);
    notifyListeners();
  }
}
