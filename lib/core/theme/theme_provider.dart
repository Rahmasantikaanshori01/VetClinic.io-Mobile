import 'package:flutter/material.dart';
import 'app_theme.dart';

export 'app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  VetThemePalette _currentPalette = AppThemes.light;

  VetThemePalette get palette => _currentPalette;
  ThemeData get themeData => AppThemes.buildThemeData(_currentPalette);

  void setTheme(String themeId) {
    _currentPalette = AppThemes.getById(themeId);
    notifyListeners();
  }
}

class ThemeScope extends InheritedNotifier<ThemeProvider> {
  const ThemeScope({
    super.key,
    required ThemeProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static VetThemePalette of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    return scope?.notifier?.palette ?? AppThemes.light;
  }

  static ThemeProvider controllerOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    return scope!.notifier!;
  }
}
