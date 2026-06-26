import 'dart:convert';

import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';

class WalletSummary {
  final double walletBalance;
  final double totalRevenue;
  final double totalWithdrawn;
  final double pendingAmount;

  const WalletSummary({
    required this.walletBalance,
    required this.totalRevenue,
    required this.totalWithdrawn,
    required this.pendingAmount,
  });

  factory WalletSummary.fromJson(Map<String, dynamic> json) => WalletSummary(
        walletBalance: _number(json['walletBalance']),
        totalRevenue: _number(json['totalRevenue']),
        totalWithdrawn: _number(json['totalWithdrawn']),
        pendingAmount: _number(json['pendingAmount']),
      );
}

class RevenuePoint {
  final String label;
  final double revenue;
  const RevenuePoint(this.label, this.revenue);
}

class RevenueAnalytics {
  final double totalRevenue;
  final List<RevenuePoint> monthlyRevenueTrend;
  final List<RevenuePoint> revenueBySubscriptionPlan;
  final List<RevenuePoint> revenueByStatus;

  const RevenueAnalytics({
    required this.totalRevenue,
    required this.monthlyRevenueTrend,
    required this.revenueBySubscriptionPlan,
    required this.revenueByStatus,
  });

  factory RevenueAnalytics.fromJson(Map<String, dynamic> json) => RevenueAnalytics(
        totalRevenue: _number(json['totalRevenue']),
        monthlyRevenueTrend: _points(json['monthlyRevenueTrend'], 'month'),
        revenueBySubscriptionPlan:
            _points(json['revenueBySubscriptionPlan'], 'planName'),
        revenueByStatus: _points(json['revenueByStatus'], 'status'),
      );
}

class RevenueRecord {
  final String date;
  final String userName;
  final String planName;
  final double amountPaid;
  final double promoterPercentage;
  final double revenueEarned;
  final String status;

  const RevenueRecord({
    required this.date,
    required this.userName,
    required this.planName,
    required this.amountPaid,
    required this.promoterPercentage,
    required this.revenueEarned,
    required this.status,
  });

  factory RevenueRecord.fromJson(Map<String, dynamic> json) => RevenueRecord(
        date: '${json['date'] ?? ''}',
        userName: '${json['userName'] ?? ''}',
        planName: '${json['planName'] ?? ''}',
        amountPaid: _number(json['amountPaid']),
        promoterPercentage: _number(json['promoterPercentage']),
        revenueEarned: _number(json['revenueEarned']),
        status: '${json['status'] ?? ''}',
      );
}

class WithdrawalRecord {
  final String requestDate;
  final double amount;
  final String status;
  final String bankAccount;
  const WithdrawalRecord({
    required this.requestDate,
    required this.amount,
    required this.status,
    required this.bankAccount,
  });

  factory WithdrawalRecord.fromJson(Map<String, dynamic> json) => WithdrawalRecord(
        requestDate: '${json['requestDate'] ?? ''}',
        amount: _number(json['amount']),
        status: '${json['status'] ?? ''}',
        bankAccount: '${json['bankAccount'] ?? ''}',
      );
}

class WalletPageResult<T> {
  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  const WalletPageResult({required this.content, required this.page, required this.size, required this.totalElements, required this.totalPages});
}

class WalletApiException implements Exception {
  final String message;
  const WalletApiException(this.message);
  @override
  String toString() => message;
}

class PromoterWalletService {
  final ApiHelper _api = ApiHelper();
  static const String _walletPath = '${ApiConstant.baseUrl}api/promoter/wallet';

  Future<WalletSummary> getWalletSummary() async {
    return WalletSummary.fromJson(
      await _getObject('${await _promoterWalletPath()}/summary'),
    );
  }

  Future<RevenueAnalytics> getRevenueAnalytics() async {
    return RevenueAnalytics.fromJson(
      await _getObject('${await _promoterWalletPath()}/analytics'),
    );
  }

  Future<WalletPageResult<RevenueRecord>> getRevenueHistory({
    int page = 0,
    int size = 10,
    String search = '',
    DateTime? fromDate,
    DateTime? toDate,
    String? status,
  }) async {
    final json = await _getObject(_url(
        '${await _promoterWalletPath()}/revenue-history', {
      'page': '$page', 'size': '$size', 'search': search,
      if (fromDate != null) 'fromDate': _date(fromDate),
      if (toDate != null) 'toDate': _date(toDate),
      if (status != null && status.isNotEmpty) 'status': status,
    }));
    return _pageResult(json, RevenueRecord.fromJson);
  }

  Future<WalletPageResult<WithdrawalRecord>> getWithdrawalHistory({
    int page = 0,
    int size = 10,
    String search = '',
    String? status,
  }) async {
    final json = await _getObject(_url('${await _promoterWalletPath()}/withdrawals', {
      'page': '$page', 'size': '$size', 'search': search,
      if (status != null && status.isNotEmpty) 'status': status,
    }));
    return _pageResult(json, WithdrawalRecord.fromJson);
  }

  Future<String> submitWithdrawal(double amount) async {
    final response = await _api.postApiWithBody('$_walletPath/withdraw', {'amount': amount});
    final decoded = _decode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300 || decoded['success'] == false) {
      throw WalletApiException('${decoded['message'] ?? 'Unable to submit withdrawal request'}');
    }
    return '${decoded['message'] ?? 'Withdrawal request submitted successfully'}';
  }

  Future<Map<String, dynamic>> _getObject(String url) async {
    final response = await _api.getApi(url);
    final decoded = _decode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300 || decoded['success'] == false) {
      throw WalletApiException('${decoded['message'] ?? 'Unable to load wallet data'}');
    }
    final data = decoded['data'];
    return Map<String, dynamic>.from(data is Map ? data : decoded);
  }

  /// The backend authorizes this promoter ID against the JWT on every GET.
  Future<String> _promoterWalletPath() async {
    final promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    final promoterId = promoter?.id;
    if (promoterId == null) {
      throw const WalletApiException('Promoter account details are unavailable');
    }
    return '$_walletPath/$promoterId';
  }
}

Map<String, dynamic> _decode(String body) {
  try {
    final value = jsonDecode(body);
    return value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
  } catch (_) {
    return <String, dynamic>{};
  }
}

WalletPageResult<T> _pageResult<T>(Map<String, dynamic> json, T Function(Map<String, dynamic>) mapper) {
  final raw = json['content'] is List ? json['content'] as List : const [];
  return WalletPageResult<T>(
    content: raw.whereType<Map>().map((item) => mapper(Map<String, dynamic>.from(item))).toList(),
    page: (json['page'] as num?)?.toInt() ?? 0,
    size: (json['size'] as num?)?.toInt() ?? 10,
    totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
    totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
  );
}

List<RevenuePoint> _points(dynamic items, String labelKey) => (items is List ? items : const [])
    .whereType<Map>()
    .map((item) => RevenuePoint('${item[labelKey] ?? ''}', _number(item['revenue'])))
    .toList();

double _number(dynamic value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
String _date(DateTime value) => '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
String _url(String path, Map<String, String> values) => Uri.parse(path).replace(queryParameters: values).toString();
