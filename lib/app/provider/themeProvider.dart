import 'package:flutter/material.dart';
import 'package:promoter_ott/data/themes/custom_theme.dart';
import 'package:promoter_ott/app/core/storage/preferences_service.dart';

class ThemeProvider extends ChangeNotifier {
  late ThemeData _selectedTheme;
  final PreferencesService _preferences;

  ThemeProvider({required PreferencesService preferences, bool isDark = false})
      : _preferences = preferences {
    _selectedTheme = isDark ? AppTheme.darkTheme : AppTheme.lightTheme;
  }

  ThemeData get getTheme => _selectedTheme;

  bool get isDark => _selectedTheme == AppTheme.darkTheme;

  Future<void> toggleTheme() async {
    _selectedTheme = isDark ? AppTheme.lightTheme : AppTheme.darkTheme;
    await _preferences.setThemeMode(isDark ? 'dark' : 'light');
    notifyListeners();
  }
}
