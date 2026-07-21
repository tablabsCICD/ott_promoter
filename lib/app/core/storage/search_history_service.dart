import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'local_database_service.dart';
import 'local_models.dart';
import 'storage_keys.dart';

class SearchHistoryService {
  SearchHistoryService(this._database, this._preferences);

  final LocalDatabaseService _database;
  final SharedPreferences _preferences;

  Future<List<Map<String, dynamic>>> getHistory(String userId) async {
    final box = await _database.openSearchHistory();
    if (box != null) {
      final entries = box.values
          .where((entry) => entry.schemaVersion == 1 && entry.userId == userId)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (entries.isNotEmpty) {
        return entries
            .map((entry) => Map<String, dynamic>.from(entry.payload))
            .toList();
      }
    }

    // First-release fallback. The legacy value is intentionally retained.
    try {
      final encoded = _preferences.getString(StorageKeys.legacySearchHistory);
      final decoded = encoded == null ? null : jsonDecode(encoded);
      if (decoded is! List) return const [];
      final values = decoded
          .whereType<Map>()
          .map((value) => Map<String, dynamic>.from(value))
          .take(50)
          .toList();
      if (box != null) await replaceHistory(userId, values);
      return values;
    } catch (_) {
      return const [];
    }
  }

  Future<void> replaceHistory(
    String userId,
    List<Map<String, dynamic>> entries,
  ) async {
    final box = await _database.openSearchHistory();
    if (box == null) return;
    final prefix = '$userId:search:';
    await box.deleteAll(
      box.keys.where((key) => key.toString().startsWith(prefix)),
    );
    final now = DateTime.now().toUtc();
    final limited = entries
        .where((entry) => entry['text']?.toString().trim().isNotEmpty ?? false)
        .take(50);
    var index = 0;
    for (final entry in limited) {
      await box.put(
        '$prefix$index',
        SearchHistoryEntry(
          payload: Map<String, dynamic>.from(entry),
          createdAt: now.subtract(Duration(microseconds: index)),
          userId: userId,
        ),
      );
      index++;
    }
  }

  Future<void> clearUser(String userId) => replaceHistory(userId, const []);
}
