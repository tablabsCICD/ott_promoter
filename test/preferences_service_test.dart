import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/storage/preferences_service.dart';
import 'package:promoter_ott/app/core/storage/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('legacy preference values and safe defaults are preserved', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.legacyLanguage: 'mr',
      StorageKeys.legacyTheme: true,
    });
    final service = SharedPreferencesService(
      await SharedPreferences.getInstance(),
    );

    expect(await service.getLanguage(), 'mr');
    expect(await service.getThemeMode(), 'dark');
    expect(await service.isOnboardingCompleted(), isFalse);
  });

  test('typed preference writes use centralized new keys', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = SharedPreferencesService(preferences);

    await service.setLanguage('en');
    await service.setThemeMode('light');
    await service.setOnboardingCompleted(true);

    expect(preferences.getString(StorageKeys.selectedLanguage), 'en');
    expect(preferences.getString(StorageKeys.themeMode), 'light');
    expect(preferences.getBool(StorageKeys.onboardingCompleted), isTrue);
  });
}
