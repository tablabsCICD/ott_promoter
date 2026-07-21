import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_storage_service.dart';
import 'cache_service.dart';
import 'local_database_service.dart';
import 'preferences_service.dart';
import 'search_history_service.dart';
import 'secure_storage_service.dart';
import 'storage_migration_service.dart';
import 'storage_keys.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  late final SharedPreferences rawPreferences;
  late final PreferencesService preferences;
  late final AuthStorageService auth;
  late final LocalDatabaseService localDatabase;
  late final CacheService cache;
  late final SearchHistoryService searchHistory;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    rawPreferences = await SharedPreferences.getInstance();
    preferences = SharedPreferencesService(rawPreferences);

    localDatabase = HiveLocalDatabaseService();
    await localDatabase.initialize();
    cache = HiveCacheService(localDatabase);
    searchHistory = SearchHistoryService(localDatabase, rawPreferences);

    final secureStorage = kIsWeb ? null : PlatformSecureStorageService();
    auth = AuthStorageService(
      preferences: rawPreferences,
      secureStorage: secureStorage,
      useSecureStorage: !kIsWeb,
    );

    if (secureStorage != null) {
      await StorageMigrationService(
        preferences: rawPreferences,
        secureStorage: secureStorage,
      ).migrate();
    }

    _initialized = true;
  }

  String currentUserNamespace() {
    try {
      final encoded = rawPreferences.getString(StorageKeys.legacyCurrentUser);
      final decoded = encoded == null ? null : jsonDecode(encoded);
      if (decoded is Map && decoded['id'] != null) {
        return decoded['id'].toString();
      }
    } catch (_) {}
    return 'anonymous';
  }
}
