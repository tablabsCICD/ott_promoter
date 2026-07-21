abstract final class StorageKeys {
  static const selectedLanguage = 'selected_language';
  static const themeMode = 'theme_mode';
  static const onboardingCompleted = 'onboarding_completed';

  static const accessToken = 'access_token_v2';
  static const refreshToken = 'refresh_token_v2';
  static const sessionId = 'session_id_v2';

  static const migrationVersion = 'storage_migration_version';
  static const accessTokenMigrated = 'migration_access_token_v1';
  static const refreshTokenMigrated = 'migration_refresh_token_v1';
  static const sessionIdMigrated = 'migration_session_id_v1';

  static const legacyAccessToken = 'token';
  static const legacyRefreshToken = 'refreshToken';
  static const legacySessionId = 'sessionId';
  static const legacyLanguage = 'langCode';
  static const legacyTheme = 'isDark';
  static const legacyLoggedIn = 'isLogin';
  static const legacyLoggedInAlias = 'isLoggedIn';
  static const legacyAuthSession = 'authSession';
  static const legacyCurrentUser = 'loggedUser';
  static const legacyCurrentPromoter = 'loggedPromoter';
  static const legacyActiveDevice = 'activeDevice';
  static const legacySearchHistory = 'query_history';
}

abstract final class HiveBoxes {
  static const searchHistory = 'search_history_v1';
  static const applicationCache = 'application_cache_v1';
}

abstract final class HiveTypeIds {
  static const cacheEntry = 41;
  static const searchHistoryEntry = 42;
}
