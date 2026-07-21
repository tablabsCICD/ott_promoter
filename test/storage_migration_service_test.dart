import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/storage/secure_storage_service.dart';
import 'package:promoter_ott/app/core/storage/storage_keys.dart';
import 'package:promoter_ott/app/core/storage/storage_migration_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemorySecureStorage implements SecureStorageService {
  String? accessToken;
  String? refreshToken;
  String? sessionId;
  bool failWrites = false;

  @override
  Future<void> clearSession() async {
    accessToken = null;
    refreshToken = null;
    sessionId = null;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;
  @override
  Future<String?> getRefreshToken() async => refreshToken;
  @override
  Future<String?> getSessionId() async => sessionId;

  void _checkWrite() {
    if (failWrites) throw StateError('secure storage unavailable');
  }

  @override
  Future<void> setAccessToken(String value) async {
    _checkWrite();
    accessToken = value;
  }

  @override
  Future<void> setRefreshToken(String value) async {
    _checkWrite();
    refreshToken = value;
  }

  @override
  Future<void> setSessionId(String value) async {
    _checkWrite();
    sessionId = value;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migrates and verifies legacy authentication values without deleting them',
      () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.legacyAccessToken: 'access',
      StorageKeys.legacyRefreshToken: 'refresh',
      StorageKeys.legacySessionId: 'session',
    });
    final preferences = await SharedPreferences.getInstance();
    final secure = MemorySecureStorage();
    final migration = StorageMigrationService(
      preferences: preferences,
      secureStorage: secure,
    );

    await migration.migrate();
    await migration.migrate();

    expect(secure.accessToken, 'access');
    expect(secure.refreshToken, 'refresh');
    expect(secure.sessionId, 'session');
    expect(preferences.getString(StorageKeys.legacyAccessToken), 'access');
    expect(
      preferences.getInt(StorageKeys.migrationVersion),
      StorageMigrationService.currentVersion,
    );
  });

  test('failed secure write retains legacy session and resumes later', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.legacyAccessToken: 'access',
    });
    final preferences = await SharedPreferences.getInstance();
    final secure = MemorySecureStorage()..failWrites = true;
    final migration = StorageMigrationService(
      preferences: preferences,
      secureStorage: secure,
    );

    await migration.migrate();

    expect(preferences.getString(StorageKeys.legacyAccessToken), 'access');
    expect(preferences.getBool(StorageKeys.accessTokenMigrated), isNot(true));

    secure.failWrites = false;
    await migration.migrate();
    expect(secure.accessToken, 'access');
    expect(preferences.getBool(StorageKeys.accessTokenMigrated), isTrue);
  });
}
