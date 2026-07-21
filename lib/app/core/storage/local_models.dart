import 'package:hive_flutter/hive_flutter.dart';

import 'storage_keys.dart';

class CacheEntry {
  const CacheEntry({
    required this.key,
    required this.payload,
    required this.createdAt,
    required this.expiresAt,
    this.userId,
    this.schemaVersion = 1,
  });

  final int schemaVersion;
  final String key;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? userId;

  bool get isExpired => !expiresAt.isAfter(DateTime.now().toUtc());
}

class CacheEntryAdapter extends TypeAdapter<CacheEntry> {
  @override
  int get typeId => HiveTypeIds.cacheEntry;

  @override
  CacheEntry read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0; i < reader.readByte(); i++)
        reader.readByte(): reader.read(),
    };
    return CacheEntry(
      schemaVersion: fields[0] as int? ?? 1,
      key: fields[1] as String,
      payload: Map<String, dynamic>.from(fields[2] as Map),
      createdAt: fields[3] as DateTime,
      expiresAt: fields[4] as DateTime,
      userId: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CacheEntry value) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(value.schemaVersion)
      ..writeByte(1)
      ..write(value.key)
      ..writeByte(2)
      ..write(value.payload)
      ..writeByte(3)
      ..write(value.createdAt)
      ..writeByte(4)
      ..write(value.expiresAt)
      ..writeByte(5)
      ..write(value.userId);
  }
}

class SearchHistoryEntry {
  const SearchHistoryEntry({
    required this.payload,
    required this.createdAt,
    required this.userId,
    this.schemaVersion = 1,
  });

  final int schemaVersion;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final String userId;
}

class SearchHistoryEntryAdapter extends TypeAdapter<SearchHistoryEntry> {
  @override
  int get typeId => HiveTypeIds.searchHistoryEntry;

  @override
  SearchHistoryEntry read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0; i < reader.readByte(); i++)
        reader.readByte(): reader.read(),
    };
    return SearchHistoryEntry(
      schemaVersion: fields[0] as int? ?? 1,
      payload: Map<String, dynamic>.from(fields[1] as Map),
      createdAt: fields[2] as DateTime,
      userId: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SearchHistoryEntry value) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(value.schemaVersion)
      ..writeByte(1)
      ..write(value.payload)
      ..writeByte(2)
      ..write(value.createdAt)
      ..writeByte(3)
      ..write(value.userId);
  }
}
