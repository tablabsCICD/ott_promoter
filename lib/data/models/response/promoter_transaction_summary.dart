class PromoterTransactionSummaryResponse {
  final String? message;
  final bool success;
  final PromoterTransactionSummary data;

  const PromoterTransactionSummaryResponse({
    this.message,
    required this.success,
    required this.data,
  });

  factory PromoterTransactionSummaryResponse.fromJson(
          Map<String, dynamic> json) =>
      PromoterTransactionSummaryResponse(
        message: json['message']?.toString(),
        success: json['success'] == true,
        data: json['data'] is Map<String, dynamic>
            ? PromoterTransactionSummary.fromJson(json['data'])
            : const PromoterTransactionSummary.zero(),
      );
}

class PromoterTransactionSummary {
  final int totalUsers;
  final double grossRevenue;
  final double netRevenue;
  final int totalTransactions;
  final int totalPurchases;

  const PromoterTransactionSummary({
    required this.totalUsers,
    required this.grossRevenue,
    required this.netRevenue,
    required this.totalTransactions,
    required this.totalPurchases,
  });

  const PromoterTransactionSummary.zero()
      : totalUsers = 0,
        grossRevenue = 0,
        netRevenue = 0,
        totalTransactions = 0,
        totalPurchases = 0;

  factory PromoterTransactionSummary.fromJson(Map<String, dynamic> json) =>
      PromoterTransactionSummary(
        totalUsers: _number(json['totalUsers']).toInt(),
        grossRevenue: _number(json['grossRevenue']).toDouble(),
        netRevenue: _number(json['netRevenue']).toDouble(),
        totalTransactions: _number(json['totalTransactions']).toInt(),
        totalPurchases: _number(json['totalPurchases']).toInt(),
      );
}

num _number(dynamic value) =>
    value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
