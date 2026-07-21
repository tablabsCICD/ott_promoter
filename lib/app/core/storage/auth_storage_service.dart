import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'secure_storage_service.dart';
import 'storage_keys.dart';

class AuthStorageService {
  AuthStorageService({
    required SharedPreferences preferences,
    required SecureStorageService? secureStorage,
    required bool useSecureStorage,
  })  : _preferences = preferences,
        _secureStorage = secureStorage,
        _useSecureStorage = useSecureStorage;

  final SharedPreferences _preferences;
  final SecureStorageService? _secureStorage;
  final bool _useSecureStorage;
  Future<void> _writeQueue = Future<void>.value();

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final completer = Completer<T>();
    _writeQueue = _writeQueue.then((_) async {
      try {
        completer.complete(await operation());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<String?> getAccessToken() async {
    if (_useSecureStorage) {
      try {
        final value = await _secureStorage?.getAccessToken();
        if (_valid(value)) return value;
      } catch (_) {
        // Release-one fallback preserves an existing valid session.
      }
    }
    return _validLegacy(StorageKeys.legacyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    if (_useSecureStorage) {
      try {
        final value = await _secureStorage?.getRefreshToken();
        if (_valid(value)) return value;
      } catch (_) {}
    }
    return _validLegacy(StorageKeys.legacyRefreshToken);
  }

  Future<String?> getSessionId() async {
    if (_useSecureStorage) {
      try {
        final value = await _secureStorage?.getSessionId();
        if (_valid(value)) return value;
      } catch (_) {}
    }
    return _validLegacy(StorageKeys.legacySessionId);
  }

  Future<void> setSession({
    required String accessToken,
    String? refreshToken,
    String? sessionId,
  }) {
    return _serialize(() async {
      if (_useSecureStorage) {
        try {
          await _secureStorage!.setAccessToken(accessToken);
          if (_valid(refreshToken)) {
            await _secureStorage.setRefreshToken(refreshToken!);
          }
          if (_valid(sessionId)) {
            await _secureStorage.setSessionId(sessionId!);
          }
          return;
        } catch (_) {
          // Keep the session functional if platform secure storage is unavailable.
        }
      }

      // Web intentionally retains its existing browser-accessible mechanism in
      // release one. This is XSS-accessible and not equivalent to Android secure
      // storage; server-set HttpOnly cookies require backend support.
      await _preferences.setString(StorageKeys.legacyAccessToken, accessToken);
      if (_valid(refreshToken)) {
        await _preferences.setString(
          StorageKeys.legacyRefreshToken,
          refreshToken!,
        );
      }
      if (_valid(sessionId)) {
        await _preferences.setString(StorageKeys.legacySessionId, sessionId!);
      }
    });
  }

  Future<void> clearSession() {
    return _serialize(() async {
      if (_useSecureStorage) {
        try {
          await _secureStorage?.clearSession();
        } catch (_) {}
      }
      await Future.wait([
        _preferences.remove(StorageKeys.legacyAccessToken),
        _preferences.remove(StorageKeys.legacyRefreshToken),
        _preferences.remove(StorageKeys.legacySessionId),
        _preferences.remove(StorageKeys.legacyAuthSession),
        _preferences.remove(StorageKeys.legacyActiveDevice),
        _preferences.remove(StorageKeys.legacyCurrentUser),
        _preferences.remove(StorageKeys.legacyCurrentPromoter),
        _preferences.setBool(StorageKeys.legacyLoggedIn, false),
        _preferences.setBool(StorageKeys.legacyLoggedInAlias, false),
      ]);
    });
  }

  String? _validLegacy(String key) {
    final value = _preferences.getString(key);
    return _valid(value) ? value : null;
  }

  bool _valid(String? value) => value != null && value.trim().isNotEmpty;
}
