import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class ThemeController extends ChangeNotifier {
  SkykidThemeMode _mode = SkykidThemeMode.dark;

  SkykidThemeMode get mode => _mode;

  void setMode(SkykidThemeMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    notifyListeners();
  }

  /// Cycles Dark Glass -> Light Glass -> Red Night -> Dark Glass
  void cycleMode() {
    switch (_mode) {
      case SkykidThemeMode.dark:
        _mode = SkykidThemeMode.light;
      case SkykidThemeMode.light:
        _mode = SkykidThemeMode.night;
      case SkykidThemeMode.night:
        _mode = SkykidThemeMode.dark;
    }
    notifyListeners();
  }
}
