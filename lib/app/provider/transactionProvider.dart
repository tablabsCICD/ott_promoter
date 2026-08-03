import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/response/promoter_transaction_summary.dart';
import 'package:promoter_ott/data/models/response/promoter_settlement_report.dart';
import 'package:promoter_ott/data/models/response/userTransactionResponse.dart';

import '../core/constant/api_constant.dart';
import '../core/network/api_helper.dart';

class TransactionProvider extends ChangeNotifier {
  TransactionProvider() {
    searchController.addListener(_debounceSearch);
  }

  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;
  String _transactionStatus = '';
  String _transactionType = '';
  int _transactionRequestId = 0;

  bool isLoadingTransactions = false;
  bool isLoadingChart = false;
  bool isLoadingSummary = false;
  String? transactionError;
  String? chartError;
  String? summaryError;

  List<UserTransactionData> _userTransactionList = [];
  List<UserTransactionData> get userTransactionList => _userTransactionList;
  List<UserTransactionData> _filteredUserTransactionList = [];
  List<UserTransactionData> get filteredUserTransactionList =>
      _filteredUserTransactionList;

  List<Map<String, dynamic>> chartData = [];
  double chartTotal = 0;
  PromoterTransactionSummary summary = const PromoterTransactionSummary.zero();
  final Map<String, PromoterSettlementReport> _settlementReportCache = {};
  final Map<String, Future<PromoterSettlementReport>> _settlementRequests = {};

  Future<int?> _loggedInUserId() async =>
      (await LocalSharePreferences.localSharePreferences.getUser())?.id;

  Future<void> fetchUserTransactions(
    String? search, {
    String? status,
    String? type,
  }) async {
    if (status != null) _transactionStatus = status;
    if (type != null) _transactionType = type;
    final requestStatus = _transactionStatus;
    final requestType = _transactionType;
    final requestId = ++_transactionRequestId;

    final userId = await _loggedInUserId();
    if (requestId != _transactionRequestId) return;
    if (userId == null) {
      transactionError = 'Promoter account information is unavailable.';
      notifyListeners();
      return;
    }

    isLoadingTransactions = true;
    transactionError = null;
    notifyListeners();
    try {
      final response = await ApiHelper().getApi(
        ApiConstant.userTransactionApi(
          userId,
          search ?? '',
          status: requestStatus,
          type: requestType,
        ),
      );
      if (requestId != _transactionRequestId) return;
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final parsed =
          UserTransactionResponse.fromJson(jsonDecode(response.body));
      if (parsed.success != true) {
        throw Exception(parsed.message ?? 'Request failed');
      }
      _userTransactionList = parsed.data ?? [];
      _filteredUserTransactionList = _userTransactionList;
    } catch (_) {
      if (requestId != _transactionRequestId) return;
      transactionError = 'Unable to load transaction data.';
    } finally {
      if (requestId == _transactionRequestId) {
        isLoadingTransactions = false;
        notifyListeners();
      }
    }
  }

  Future<void> fetchChart({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final userId = await _loggedInUserId();
    if (userId == null) {
      chartError = 'Promoter account information is unavailable.';
      notifyListeners();
      return;
    }
    isLoadingChart = true;
    chartError = null;
    notifyListeners();
    final dateFormat = DateFormat('yyyy-MM-dd');
    try {
      final response = await ApiHelper().getApi(
        ApiConstant.totalIncentiveGraphWithLocationByUserId(
          userId,
          startDate == null ? null : dateFormat.format(startDate),
          endDate == null ? null : dateFormat.format(endDate),
          isYear,
          isMonth,
          isWeek,
          null,
          null,
          null,
          null,
        ),
      );
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Request failed');
      }
      chartData = (body['data'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((item) => {
                'label': item['label']?.toString() ?? '',
                'value': _asDouble(item['value']),
              })
          .toList();
      chartTotal = _asDouble(body['total']);
    } catch (_) {
      chartError = 'Unable to load graph data.';
    } finally {
      isLoadingChart = false;
      notifyListeners();
    }
  }

  Future<void> fetchSummary({DateTime? startDate, DateTime? endDate}) async {
    final userId = await _loggedInUserId();
    if (userId == null) {
      summaryError = 'Promoter account information is unavailable.';
      notifyListeners();
      return;
    }
    isLoadingSummary = true;
    summaryError = null;
    notifyListeners();
    final format = DateFormat('yyyy-MM-dd');
    try {
      final response = await ApiHelper().getApi(
        ApiConstant.promoterTransactionSummary(
          userId,
          startDate == null ? null : format.format(startDate),
          endDate == null ? null : format.format(endDate),
        ),
      );
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final parsed = PromoterTransactionSummaryResponse.fromJson(
        jsonDecode(response.body),
      );
      if (!parsed.success) throw Exception(parsed.message ?? 'Request failed');
      summary = parsed.data;
    } catch (_) {
      // The proposed summary endpoint may not exist yet. Never infer financial
      // values from incomplete transaction fields; retain an honest zero state.
      summary = const PromoterTransactionSummary.zero();
      summaryError = 'Summary data is currently unavailable.';
    } finally {
      isLoadingSummary = false;
      notifyListeners();
    }
  }

  Future<PromoterSettlementReport> fetchSettlementReport({
    required int transactionId,
    String? settlementBatchReference,
    DateTime? fromDate,
    DateTime? toDate,
    bool forceRefresh = false,
  }) async {
    final format = DateFormat('yyyy-MM-dd');
    final key = [
      transactionId,
      settlementBatchReference ?? '',
      fromDate == null ? '' : format.format(fromDate),
      toDate == null ? '' : format.format(toDate),
    ].join('|');
    if (!forceRefresh && _settlementReportCache.containsKey(key)) {
      return _settlementReportCache[key]!;
    }
    if (_settlementRequests.containsKey(key)) return _settlementRequests[key]!;

    final request = _loadSettlementReport(
      transactionId: transactionId,
      settlementBatchReference: settlementBatchReference,
      fromDate: fromDate,
      toDate: toDate,
    );
    _settlementRequests[key] = request;
    try {
      final report = await request;
      _settlementReportCache[key] = report;
      return report;
    } finally {
      _settlementRequests.remove(key);
    }
  }

  Future<PromoterSettlementReport> _loadSettlementReport({
    required int transactionId,
    String? settlementBatchReference,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final preferences = LocalSharePreferences.localSharePreferences;
    final user = await preferences.getUser();
    final promoter = await preferences.getPromoter();
    if (user?.id == null || promoter?.id == null) {
      throw const PromoterSettlementReportException(
        'Promoter account information is unavailable.',
      );
    }
    final format = DateFormat('yyyy-MM-dd');
    try {
      final response = await ApiHelper().getApi(
        ApiConstant.promoterTransactionSettlementReport(
          transactionId: transactionId,
          userId: user!.id!,
          promoterId: promoter!.id!,
          settlementBatchReference: settlementBatchReference,
          fromDate: fromDate == null ? null : format.format(fromDate),
          toDate: toDate == null ? null : format.format(toDate),
        ),
      );
      if (response.statusCode != 200) {
        throw PromoterSettlementReportException(
          _settlementErrorMessage(response.statusCode),
          statusCode: response.statusCode,
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const PromoterSettlementReportException(
          'The settlement report response is invalid.',
        );
      }
      final report = PromoterSettlementReport.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      if (!report.success) {
        throw PromoterSettlementReportException(
          report.message.isEmpty
              ? 'Unable to load the settlement report.'
              : report.message,
        );
      }
      return report;
    } on PromoterSettlementReportException {
      rethrow;
    } catch (_) {
      throw const PromoterSettlementReportException(
        'Unable to load the settlement report. Check your connection and retry.',
      );
    }
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    _searchDebounce?.cancel();
    fetchUserTransactions('');
  }

  void _debounceSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 500),
      () => fetchUserTransactions(searchController.text.trim()),
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }
}

double _asDouble(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

String _settlementErrorMessage(int statusCode) {
  switch (statusCode) {
    case 400:
      return 'The settlement report request is invalid.';
    case 401:
      return 'Your session has expired. Please sign in again.';
    case 403:
      return 'You do not have permission to view this transaction.';
    case 404:
      return 'Settlement report not found for this transaction.';
    default:
      return 'Unable to load the settlement report. Please retry.';
  }
}
