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
  final int totalTransactions;
  final int totalPurchases;
  final double customerPayment;
  final double baseAmount;
  final double gstAmount;
  final double gatewayCharges;
  final double netRevenue;
  final double promoterCommissionPercentage;
  final double promoterGrossAmount;
  final double tdsAmount;
  final double amountAfterTds;
  final double payoutCharge;
  final double totalDeductions;
  final double finalPayableAmount;

  const PromoterTransactionSummary({
    required this.totalUsers,
    required this.totalTransactions,
    required this.totalPurchases,
    required this.customerPayment,
    required this.baseAmount,
    required this.gstAmount,
    required this.gatewayCharges,
    required this.netRevenue,
    required this.promoterCommissionPercentage,
    required this.promoterGrossAmount,
    required this.tdsAmount,
    required this.amountAfterTds,
    required this.payoutCharge,
    required this.totalDeductions,
    required this.finalPayableAmount,
  });

  const PromoterTransactionSummary.zero()
      : totalUsers = 0,
        totalTransactions = 0,
        totalPurchases = 0,
        customerPayment = 0,
        baseAmount = 0,
        gstAmount = 0,
        gatewayCharges = 0,
        netRevenue = 0,
        promoterCommissionPercentage = 0,
        promoterGrossAmount = 0,
        tdsAmount = 0,
        amountAfterTds = 0,
        payoutCharge = 0,
        totalDeductions = 0,
        finalPayableAmount = 0;

  factory PromoterTransactionSummary.fromJson(Map<String, dynamic> json) =>
      PromoterTransactionSummary(
        totalUsers: _number(json['totalUsers']).toInt(),
        totalTransactions: _number(json['totalTransactions']).toInt(),
        totalPurchases: _number(json['totalPurchases']).toInt(),
        customerPayment: _number(json['customerPayment']).toDouble(),
        baseAmount: _number(json['baseAmount']).toDouble(),
        gstAmount: _number(json['gstAmount']).toDouble(),
        gatewayCharges: _number(json['gatewayCharges']).toDouble(),
        netRevenue: _number(json['netRevenue']).toDouble(),
        promoterCommissionPercentage:
            _number(json['promoterCommissionPercentage']).toDouble(),
        promoterGrossAmount:
            _number(json['promoterGrossAmount']).toDouble(),
        tdsAmount: _number(json['tdsAmount']).toDouble(),
        amountAfterTds: _number(json['amountAfterTds']).toDouble(),
        payoutCharge: _number(json['payoutCharge']).toDouble(),
        totalDeductions: _number(json['totalDeductions']).toDouble(),
        finalPayableAmount: _number(json['finalPayableAmount']).toDouble(),
      );
}

num _number(dynamic value) =>
    value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
