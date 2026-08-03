class PromoterDashboardOverview {
  final int totalUsers;
  final int totalPurchases;
  final int totalTransactions;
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
  final double thisMonthFinalPayableAmount;
  final List<PromoterDashboardActivity> recentActivities;

  const PromoterDashboardOverview({
    required this.totalUsers,
    required this.totalPurchases,
    required this.totalTransactions,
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
    required this.thisMonthFinalPayableAmount,
    required this.recentActivities,
  });

  const PromoterDashboardOverview.zero()
      : totalUsers = 0,
        totalPurchases = 0,
        totalTransactions = 0,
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
        finalPayableAmount = 0,
        thisMonthFinalPayableAmount = 0,
        recentActivities = const [];

  factory PromoterDashboardOverview.fromJson(Map<String, dynamic> json) =>
      PromoterDashboardOverview(
        totalUsers: _number(json['totalUsers']).toInt(),
        totalPurchases: _number(json['totalPurchases']).toInt(),
        totalTransactions: _number(json['totalTransactions']).toInt(),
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
        thisMonthFinalPayableAmount:
            _number(json['thisMonthFinalPayableAmount']).toDouble(),
        recentActivities: (json['recentActivities'] as List? ?? const [])
            .whereType<Map>()
            .map((activity) => PromoterDashboardActivity.fromJson(
                  Map<String, dynamic>.from(activity),
                ))
            .toList(),
      );

  // Compatibility getters keep existing dashboard consumers functional.
  double get totalEarnings => finalPayableAmount;
  double get grossEarnings => customerPayment;
  double get thisMonthEarnings => thisMonthFinalPayableAmount;
  int get clicks => totalTransactions;
  int get signups => totalUsers;
  int get paidViews => totalPurchases;
  double get commission => promoterGrossAmount;
}

class PromoterDashboardActivity {
  final String id;
  final String type;
  final String title;
  final String subtitle;
  final int? occurredAt;
  final double amount;

  const PromoterDashboardActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.occurredAt,
    required this.amount,
  });

  factory PromoterDashboardActivity.fromJson(Map<String, dynamic> json) =>
      PromoterDashboardActivity(
        id: json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        subtitle: json['subtitle']?.toString() ?? '',
        occurredAt: _nullableInt(json['occurredAt']),
        amount: _number(json['amount']).toDouble(),
      );
}

num _number(dynamic value) =>
    value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;

int? _nullableInt(dynamic value) {
  if (value == null) return null;
  return _number(value).toInt();
}
