import 'package:hive_flutter/hive_flutter.dart';

import 'local_models.dart';
import 'storage_keys.dart';

abstract interface class LocalDatabaseService {
  bool get isAvailable;
  Future<void> initialize();
  Future<Box<SearchHistoryEntry>?> openSearchHistory();
  Future<Box<CacheEntry>?> openApplicationCache();
}

class HiveLocalDatabaseService implements LocalDatabaseService {
  bool _available = false;

  @override
  bool get isAvailable => _available;

  @override
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();
      if (!Hive.isAdapterRegistered(HiveTypeIds.cacheEntry)) {
        Hive.registerAdapter(CacheEntryAdapter());
      }
      if (!Hive.isAdapterRegistered(HiveTypeIds.searchHistoryEntry)) {
        Hive.registerAdapter(SearchHistoryEntryAdapter());
      }
      _available = true;
    } catch (_) {
      _available = false;
    }
  }

  @override
  Future<Box<SearchHistoryEntry>?> openSearchHistory() async {
    if (!_available) return null;
    try {
      return Hive.isBoxOpen(HiveBoxes.searchHistory)
          ? Hive.box<SearchHistoryEntry>(HiveBoxes.searchHistory)
          : await Hive.openBox<SearchHistoryEntry>(HiveBoxes.searchHistory);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Box<CacheEntry>?> openApplicationCache() async {
    if (!_available) return null;
    try {
      return Hive.isBoxOpen(HiveBoxes.applicationCache)
          ? Hive.box<CacheEntry>(HiveBoxes.applicationCache)
          : await Hive.openBox<CacheEntry>(HiveBoxes.applicationCache);
    } catch (_) {
      return null;
    }
  }
}
