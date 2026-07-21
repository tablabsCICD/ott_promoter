import 'package:shared_preferences/shared_preferences.dart';

import 'storage_keys.dart';

abstract interface class PreferencesService {
  Future<String?> getLanguage();
  Future<void> setLanguage(String value);
  Future<String> getThemeMode();
  Future<void> setThemeMode(String value);
  Future<bool> isOnboardingCompleted();
  Future<void> setOnboardingCompleted(bool value);
  Future<bool> isLoggedIn();
}

class SharedPreferencesService implements PreferencesService {
  SharedPreferencesService(this._preferences);

  final SharedPreferences _preferences;

  SharedPreferences get legacyPreferences => _preferences;

  @override
  Future<String?> getLanguage() async =>
      _preferences.getString(StorageKeys.selectedLanguage) ??
      _preferences.getString(StorageKeys.legacyLanguage);

  @override
  Future<void> setLanguage(String value) async {
    await _preferences.setString(StorageKeys.selectedLanguage, value);
  }

  @override
  Future<String> getThemeMode() async {
    final current = _preferences.getString(StorageKeys.themeMode);
    if (current == 'dark' || current == 'light' || current == 'system') {
      return current!;
    }
    return (_preferences.getBool(StorageKeys.legacyTheme) ?? false)
        ? 'dark'
        : 'light';
  }

  @override
  Future<void> setThemeMode(String value) async {
    if (value != 'dark' && value != 'light' && value != 'system') {
      throw ArgumentError.value(value, 'value', 'Unsupported theme mode');
    }
    await _preferences.setString(StorageKeys.themeMode, value);
  }

  @override
  Future<bool> isOnboardingCompleted() async =>
      _preferences.getBool(StorageKeys.onboardingCompleted) ?? false;

  @override
  Future<void> setOnboardingCompleted(bool value) async {
    await _preferences.setBool(StorageKeys.onboardingCompleted, value);
  }

  @override
  Future<bool> isLoggedIn() async =>
      (_preferences.getBool(StorageKeys.legacyLoggedInAlias) ?? false) ||
      (_preferences.getBool(StorageKeys.legacyLoggedIn) ?? false);
}
