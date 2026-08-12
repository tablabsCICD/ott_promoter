import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';

class SettlementProvider with ChangeNotifier {
  List<SettlementRecord> _records = [];
  bool _isLoading = false;
  bool _isPageLoading = false;
  String? _errorMessage;
  int _currentPage = 0;
  int _pageSize = 10;
  int _totalPages = 0;
  int _totalElements = 0;
  int _numberOfElements = 0;
  bool _first = true;
  bool _last = true;
  int _requestId = 0;

  List<SettlementRecord> get records => List.unmodifiable(_records);
  bool get isLoading => _isLoading;
  bool get isPageLoading => _isPageLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;
  int get pageSize => _pageSize;
  int get numberOfElements => _numberOfElements;
  bool get first => _first;
  bool get last => _last;

  Future<void> fetchSettlementRecords({int? page, bool initial = false}) async {
    final requestedPage = page ?? (initial ? 0 : _currentPage);
    if (requestedPage < 0 || _pageSize < 1 || _pageSize > 100) return;
    final requestId = ++_requestId;

    if (initial || _records.isEmpty) {
      _isLoading = true;
    } else {
      _isPageLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final preferences = LocalSharePreferences.localSharePreferences;
      final promoter = await preferences.getPromoter();

      if (promoter?.id == null) {
        throw const FormatException(
          'Your promoter profile is unavailable. Please sign in again.',
        );
      }
      final level = _normalizeLevel(promoter!.level);
      if (level == null) {
        throw const FormatException(
          'Invalid promoter level or pagination parameters.',
        );
      }

      final apiUrl = ApiConstant.getPromoterSettlementList(
        promoterId: promoter.id!,
        promoterLevel: level,
        page: requestedPage,
        size: _pageSize,
      );
      final response = await ApiHelper().getApi(apiUrl);
      if (requestId != _requestId) return;
      if (response.statusCode != 200) {
        throw _SettlementHttpException(
          response.statusCode,
          _backendMessage(response.body),
        );
      }

      final decoded = json.decode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Invalid settlement response');
      }
      final parsed = SettlementResponse.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      if (!parsed.success) {
        throw FormatException(parsed.message.isEmpty
            ? 'Unable to fetch promoter settlements. Please try again.'
            : parsed.message);
      }

      // The endpoint is promoter-scoped. This second guard prevents accidental
      // cross-promoter rows if a legacy backend returns a broader data set.
      final scopedRecords = parsed.data.where((record) {
        final idMatches =
            record.promoterId == null || record.promoterId == promoter.id;
        final recordLevel = record.promoterLevel.trim();
        final levelMatches = recordLevel.isEmpty ||
            recordLevel.toLowerCase() == level.toLowerCase();
        return idMatches && levelMatches;
      }).toList();

      _records = scopedRecords;
      _currentPage = parsed.page;
      _totalPages = parsed.totalPages;
      _totalElements = parsed.totalElements;
      _numberOfElements = parsed.numberOfElements;
      _first = parsed.first;
      _last = parsed.last;
      _errorMessage = null;
    } on FormatException catch (error) {
      if (requestId != _requestId) return;
      _errorMessage = error.message;
      if (initial) _records = [];
    } on _SettlementHttpException catch (error) {
      if (requestId != _requestId) return;
      _errorMessage = _errorFor(error);
      if (initial) _records = [];
    } catch (_) {
      if (requestId != _requestId) return;
      _errorMessage = 'Unable to fetch promoter settlements. Please try again.';
      if (initial) _records = [];
    } finally {
      if (requestId != _requestId) return;
      _isLoading = false;
      _isPageLoading = false;
      notifyListeners();
    }
  }

  Future<void> goToPage(int page) async {
    if (_isLoading || _isPageLoading || page < 0 || page >= _totalPages) return;
    await fetchSettlementRecords(page: page);
  }

  Future<void> changePageSize(int size) async {
    if (_isLoading || _isPageLoading || size < 1 || size > 100) return;
    _pageSize = size;
    await fetchSettlementRecords(page: 0, initial: true);
  }

  static String? _normalizeLevel(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'national':
        return 'National';
      case 'state':
        return 'State';
      case 'district':
        return 'District';
      case 'taluka':
        return 'Taluka';
      case 'influencer':
        return 'Influencer';
      default:
        return null;
    }
  }

  static String? _backendMessage(String body) {
    try {
      final value = json.decode(body);
      return value is Map ? value['message']?.toString() : null;
    } catch (_) {
      return null;
    }
  }

  static String _errorFor(_SettlementHttpException error) {
    switch (error.statusCode) {
      case 400:
        return 'Invalid promoter level or pagination parameters.';
      case 403:
        return 'You are not allowed to access these settlements.';
      case 404:
        return 'Promoter not found.';
      case 500:
        return 'Unable to fetch promoter settlements. Please try again.';
      default:
        return error.message?.trim().isNotEmpty == true
            ? error.message!
            : 'Unable to fetch promoter settlements. Please try again.';
    }
  }
}

class _SettlementHttpException implements Exception {
  final int statusCode;
  final String? message;
  const _SettlementHttpException(this.statusCode, this.message);
}
