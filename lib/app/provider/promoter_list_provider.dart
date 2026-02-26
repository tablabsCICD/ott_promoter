import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/entity/location.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

class PromoterListProvider with ChangeNotifier {
  List<PromoterObject> _promoters = <PromoterObject>[];
  bool _isLoading = false;
  String? _error;
  String? _message;
  int? _statusCode;
  DateTime? _lastSyncedAt;

  List<PromoterObject> get promoters => _promoters;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get message => _message;
  int? get statusCode => _statusCode;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  void clear() {
    _promoters = <PromoterObject>[];
    _error = null;
    _message = null;
    _statusCode = null;
    _lastSyncedAt = null;
    notifyListeners();
  }

  Future<void> fetchPromoters(
    int? promoterId,
    String? search,
    String? level,
  ) async {
    _isLoading = true;
    _error = null;
    _message = null;
    notifyListeners();

    try {
      final resolvedPromoterId = promoterId ??
          (await LocalSharePreferences.localSharePreferences.getPromoter())?.id;

      if (resolvedPromoterId == null) {
        _error = "Promoter info not available.";
        _isLoading = false;
        notifyListeners();
        return;
      }

      final safeSearch = Uri.encodeQueryComponent((search ?? '').trim());
      final safeLevel = Uri.encodeQueryComponent((level ?? '').trim());

      final String apiUrl = ApiConstant.getPromoterListByPromoterId(
        resolvedPromoterId,
        safeSearch,
        safeLevel,
      );

      final response = await ApiHelper().getApi(apiUrl);
      _statusCode = response.statusCode;

      final responseBody = _safeDecodeJson(response.body);
      _message = responseBody['message']?.toString();

      if (response.statusCode != 200) {
        _promoters = <PromoterObject>[];
        _error = _message ??
            "Failed to fetch promoters (Status code: ${response.statusCode}).";
        _isLoading = false;
        notifyListeners();
        return;
      }

      final success = responseBody['success'] == true;
      if (!success) {
        _promoters = <PromoterObject>[];
        _error = _message ?? "Unable to fetch promoter list.";
        _isLoading = false;
        notifyListeners();
        return;
      }

      final rawList = ((responseBody['data'] ?? const {})['data']);
      if (rawList is! List) {
        _promoters = <PromoterObject>[];
        _error = "Invalid response format for promoter list.";
        _isLoading = false;
        notifyListeners();
        return;
      }

      _promoters = _parsePromoterList(rawList);
      _lastSyncedAt = DateTime.now();

      if (_promoters.isEmpty) {
        _error = null;
        _message = "No promoters found.";
      }
    } catch (e) {
      _promoters = <PromoterObject>[];
      _error = "Something went wrong: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  Map<String, dynamic> _safeDecodeJson(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  List<PromoterObject> _parsePromoterList(List<dynamic> rawList) {
    final List<PromoterObject> items = <PromoterObject>[];

    for (final dynamic entry in rawList) {
      if (entry is! Map) continue;

      final map = Map<String, dynamic>.from(entry);
      map['createdDate'] = _normalizeDate(map['createdDate']);

      try {
        items.add(PromoterObject.fromJson(map));
      } catch (_) {
        items.add(_fallbackPromoterFromMap(map));
      }
    }

    return items;
  }

  String? _normalizeDate(dynamic input) {
    if (input == null) return null;
    final value = input.toString().trim();
    if (value.isEmpty) return null;

    final dateOnly = value.length >= 10 ? value.substring(0, 10) : value;
    final chunks = dateOnly.split('-');
    if (chunks.length != 3) return value;

    final year = int.tryParse(chunks[0]);
    final month = int.tryParse(chunks[1]);
    final day = int.tryParse(chunks[2]);
    if (year == null || month == null || day == null) return value;
    if (month < 1 || month > 12) return value;
    if (day < 1 || day > 31) return value;

    return '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';
  }

  PromoterObject _fallbackPromoterFromMap(Map<String, dynamic> map) {
    User? user;
    Location? location;
    DateTime? createdDate;

    try {
      if (map['userId'] is Map) {
        user = User.fromJson(Map<String, dynamic>.from(map['userId'] as Map));
      }
    } catch (_) {}

    try {
      if (map['location'] is Map) {
        location = Location.fromJson(
            Map<String, dynamic>.from(map['location'] as Map));
      }
    } catch (_) {}

    try {
      final date = _normalizeDate(map['createdDate']);
      if (date != null) {
        createdDate = DateTime.tryParse(date);
      }
    } catch (_) {}

    return PromoterObject(
      id: map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}'),
      promoterName: map['promoterName']?.toString(),
      level: map['level']?.toString(),
      location: location,
      userId: user,
      role: map['role']?.toString(),
      status: map['status']?.toString(),
      access: map['access']?.toString(),
      createdDate: createdDate,
      promoterId: map['promoterId'],
      active: map['active'] == true,
    );
  }
}
