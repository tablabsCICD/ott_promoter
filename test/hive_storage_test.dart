import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:promoter_ott/app/core/storage/cache_service.dart';
import 'package:promoter_ott/app/core/storage/local_database_service.dart';
import 'package:promoter_ott/app/core/storage/local_models.dart';
import 'package:promoter_ott/app/core/storage/storage_keys.dart';

class TestDatabase implements LocalDatabaseService {
  @override
  bool get isAvailable => true;

  @override
  Future<void> initialize() async {}

  @override
  Future<Box<CacheEntry>?> openApplicationCache() async =>
      Hive.openBox<CacheEntry>(HiveBoxes.applicationCache);

  @override
  Future<Box<SearchHistoryEntry>?> openSearchHistory() async =>
      Hive.openBox<SearchHistoryEntry>(HiveBoxes.searchHistory);
}

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('promoter_storage_test_');
    Hive.init(directory.path);
    if (!Hive.isAdapterRegistered(HiveTypeIds.cacheEntry)) {
      Hive.registerAdapter(CacheEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.searchHistoryEntry)) {
      Hive.registerAdapter(SearchHistoryEntryAdapter());
    }
  });

  tearDown(() async {
    await Hive.close();
    if (directory.existsSync()) await directory.delete(recursive: true);
  });

  test('adapter IDs are unique and models serialize correctly', () async {
    expect(HiveTypeIds.cacheEntry, isNot(HiveTypeIds.searchHistoryEntry));
    final box = await Hive.openBox<CacheEntry>(HiveBoxes.applicationCache);
    final now = DateTime.now().toUtc();
    final entry = CacheEntry(
      key: 'dashboard',
      payload: {'count': 4},
      createdAt: now,
      expiresAt: now.add(const Duration(minutes: 5)),
      userId: '6',
    );

    await box.put('6:cache:dashboard', entry);
    final restored = box.get('6:cache:dashboard');

    expect(restored?.schemaVersion, 1);
    expect(restored?.payload, {'count': 4});
    expect(restored?.userId, '6');
  });

  test('expired cache is ignored and user records are isolated', () async {
    final database = TestDatabase();
    final cache = HiveCacheService(database);
    final box = await database.openApplicationCache();
    final now = DateTime.now().toUtc();
    await box!.put(
      '6:cache:dashboard',
      CacheEntry(
        key: 'dashboard',
        payload: {'count': 4},
        createdAt: now.subtract(const Duration(minutes: 2)),
        expiresAt: now.subtract(const Duration(minutes: 1)),
        userId: '6',
      ),
    );
    await cache.put(
      'dashboard',
      {'count': 8},
      ttl: const Duration(minutes: 5),
      userId: '7',
    );

    expect(await cache.get('dashboard', userId: '6'), isNull);
    expect(await cache.get('dashboard', userId: '7'), {'count': 8});
    expect(await cache.get('dashboard', userId: '8'), isNull);
  });
}
