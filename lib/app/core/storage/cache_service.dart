import 'local_database_service.dart';
import 'local_models.dart';

abstract interface class CacheService {
  Future<Map<String, dynamic>?> get(String key, {String? userId});
  Future<void> put(
    String key,
    Map<String, dynamic> payload, {
    required Duration ttl,
    String? userId,
  });
  Future<void> clearUser(String userId);
  Future<void> removeExpired();
}

class HiveCacheService implements CacheService {
  HiveCacheService(this._database, {this.maximumEntries = 100});

  final LocalDatabaseService _database;
  final int maximumEntries;

  String _key(String key, String? userId) => '${userId ?? 'global'}:cache:$key';

  @override
  Future<Map<String, dynamic>?> get(String key, {String? userId}) async {
    final box = await _database.openApplicationCache();
    if (box == null) return null;
    try {
      final storageKey = _key(key, userId);
      final entry = box.get(storageKey);
      if (entry == null || entry.schemaVersion != 1 || entry.isExpired) {
        if (entry != null) await box.delete(storageKey);
        return null;
      }
      return Map<String, dynamic>.from(entry.payload);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> put(
    String key,
    Map<String, dynamic> payload, {
    required Duration ttl,
    String? userId,
  }) async {
    if (ttl <= Duration.zero) return;
    final box = await _database.openApplicationCache();
    if (box == null) return;
    try {
      await removeExpired();
      if (box.length >= maximumEntries && box.isNotEmpty) {
        await box.delete(box.keyAt(0));
      }
      final now = DateTime.now().toUtc();
      await box.put(
        _key(key, userId),
        CacheEntry(
          key: key,
          payload: payload,
          createdAt: now,
          expiresAt: now.add(ttl),
          userId: userId,
        ),
      );
    } catch (_) {
      // Cache failure must not affect the source-of-truth request.
    }
  }

  @override
  Future<void> clearUser(String userId) async {
    final box = await _database.openApplicationCache();
    if (box == null) return;
    final prefix = '$userId:cache:';
    final keys = box.keys.where((key) => key.toString().startsWith(prefix));
    await box.deleteAll(keys);
  }

  @override
  Future<void> removeExpired() async {
    final box = await _database.openApplicationCache();
    if (box == null) return;
    final expired = <dynamic>[];
    for (final key in box.keys) {
      try {
        final entry = box.get(key);
        if (entry == null || entry.schemaVersion != 1 || entry.isExpired) {
          expired.add(key);
        }
      } catch (_) {
        expired.add(key);
      }
    }
    await box.deleteAll(expired);
  }
}
