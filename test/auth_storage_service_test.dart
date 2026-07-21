import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/storage/auth_storage_service.dart';
import 'package:promoter_ott/app/core/storage/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'storage_migration_service_test.dart' show MemorySecureStorage;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('secure read failure falls back to the valid legacy session', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.legacyAccessToken: 'legacy-access',
    });
    final preferences = await SharedPreferences.getInstance();
    final secure = MemorySecureStorage();
    final service = AuthStorageService(
      preferences: preferences,
      secureStorage: secure,
      useSecureStorage: true,
    );

    expect(await service.getAccessToken(), 'legacy-access');
  });

  test('logout clears new and legacy auth state but keeps preferences', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.legacyAccessToken: 'legacy-access',
      StorageKeys.legacySessionId: 'legacy-session',
      StorageKeys.legacyLoggedIn: true,
      StorageKeys.legacyTheme: true,
    });
    final preferences = await SharedPreferences.getInstance();
    final secure = MemorySecureStorage()
      ..accessToken = 'new-access'
      ..sessionId = 'new-session';
    final service = AuthStorageService(
      preferences: preferences,
      secureStorage: secure,
      useSecureStorage: true,
    );

    await service.clearSession();

    expect(secure.accessToken, isNull);
    expect(preferences.getString(StorageKeys.legacyAccessToken), isNull);
    expect(preferences.getBool(StorageKeys.legacyLoggedIn), isFalse);
    expect(preferences.getBool(StorageKeys.legacyTheme), isTrue);
  });

  test('web-compatible implementation writes only the legacy browser location',
      () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final service = AuthStorageService(
      preferences: preferences,
      secureStorage: null,
      useSecureStorage: false,
    );

    await service.setSession(
      accessToken: 'access',
      refreshToken: 'refresh',
      sessionId: 'session',
    );

    expect(preferences.getString(StorageKeys.legacyAccessToken), 'access');
    expect(preferences.getString(StorageKeys.legacyRefreshToken), 'refresh');
    expect(preferences.getString(StorageKeys.legacySessionId), 'session');
  });
}
