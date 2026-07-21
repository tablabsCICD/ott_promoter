import 'package:shared_preferences/shared_preferences.dart';

import 'secure_storage_service.dart';
import 'storage_keys.dart';

class StorageMigrationService {
  StorageMigrationService({
    required SharedPreferences preferences,
    required SecureStorageService secureStorage,
  })  : _preferences = preferences,
        _secureStorage = secureStorage;

  static const currentVersion = 1;

  final SharedPreferences _preferences;
  final SecureStorageService _secureStorage;

  Future<void> migrate() async {
    await _migrateValue(
      legacyKey: StorageKeys.legacyAccessToken,
      completedKey: StorageKeys.accessTokenMigrated,
      readNew: _secureStorage.getAccessToken,
      writeNew: _secureStorage.setAccessToken,
    );
    await _migrateValue(
      legacyKey: StorageKeys.legacyRefreshToken,
      completedKey: StorageKeys.refreshTokenMigrated,
      readNew: _secureStorage.getRefreshToken,
      writeNew: _secureStorage.setRefreshToken,
    );
    await _migrateValue(
      legacyKey: StorageKeys.legacySessionId,
      completedKey: StorageKeys.sessionIdMigrated,
      readNew: _secureStorage.getSessionId,
      writeNew: _secureStorage.setSessionId,
    );

    final stepsComplete =
        (_preferences.getBool(StorageKeys.accessTokenMigrated) ?? false) &&
            (_preferences.getBool(StorageKeys.refreshTokenMigrated) ?? false) &&
            (_preferences.getBool(StorageKeys.sessionIdMigrated) ?? false);
    if (stepsComplete) {
      await _preferences.setInt(
        StorageKeys.migrationVersion,
        currentVersion,
      );
    }
  }

  Future<void> _migrateValue({
    required String legacyKey,
    required String completedKey,
    required Future<String?> Function() readNew,
    required Future<void> Function(String value) writeNew,
  }) async {
    if (_preferences.getBool(completedKey) ?? false) return;
    try {
      final existing = await readNew();
      if (_valid(existing)) {
        await _preferences.setBool(completedKey, true);
        return;
      }

      final legacy = _preferences.getString(legacyKey);
      if (!_valid(legacy)) {
        await _preferences.setBool(completedKey, true);
        return;
      }

      await writeNew(legacy!);
      final verified = await readNew();
      if (verified == legacy) {
        await _preferences.setBool(completedKey, true);
      }
    } catch (_) {
      // The legacy value remains untouched and migration resumes next startup.
    }
  }

  bool _valid(String? value) => value != null && value.trim().isNotEmpty;
}
