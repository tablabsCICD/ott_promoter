import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'storage_keys.dart';

abstract interface class SecureStorageService {
  Future<String?> getAccessToken();
  Future<void> setAccessToken(String value);
  Future<String?> getRefreshToken();
  Future<void> setRefreshToken(String value);
  Future<String?> getSessionId();
  Future<void> setSessionId(String value);
  Future<void> clearSession();
}

class PlatformSecureStorageService implements SecureStorageService {
  PlatformSecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> getAccessToken() =>
      _storage.read(key: StorageKeys.accessToken);

  @override
  Future<void> setAccessToken(String value) =>
      _storage.write(key: StorageKeys.accessToken, value: value);

  @override
  Future<String?> getRefreshToken() =>
      _storage.read(key: StorageKeys.refreshToken);

  @override
  Future<void> setRefreshToken(String value) =>
      _storage.write(key: StorageKeys.refreshToken, value: value);

  @override
  Future<String?> getSessionId() => _storage.read(key: StorageKeys.sessionId);

  @override
  Future<void> setSessionId(String value) =>
      _storage.write(key: StorageKeys.sessionId, value: value);

  @override
  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: StorageKeys.accessToken),
      _storage.delete(key: StorageKeys.refreshToken),
      _storage.delete(key: StorageKeys.sessionId),
    ]);
  }
}
