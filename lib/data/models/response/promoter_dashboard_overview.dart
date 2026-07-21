class PromoterDashboardOverview {
  final double totalEarnings;
  final double thisMonthEarnings;
  final int clicks;
  final int signups;
  final int paidViews;
  final double commission;
  final List<PromoterDashboardActivity> recentActivities;

  const PromoterDashboardOverview({
    required this.totalEarnings,
    required this.thisMonthEarnings,
    required this.clicks,
    required this.signups,
    required this.paidViews,
    required this.commission,
    required this.recentActivities,
  });

  const PromoterDashboardOverview.zero()
      : totalEarnings = 0,
        thisMonthEarnings = 0,
        clicks = 0,
        signups = 0,
        paidViews = 0,
        commission = 0,
        recentActivities = const [];

  factory PromoterDashboardOverview.fromJson(Map<String, dynamic> json) =>
      PromoterDashboardOverview(
        totalEarnings: _number(json['totalEarnings']).toDouble(),
        thisMonthEarnings: _number(json['thisMonthEarnings']).toDouble(),
        clicks: _number(json['clicks']).toInt(),
        signups: _number(json['signups']).toInt(),
        paidViews: _number(json['paidViews']).toInt(),
        commission: _number(json['commission']).toDouble(),
        recentActivities: (json['recentActivities'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PromoterDashboardActivity.fromJson)
            .toList(),
      );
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
