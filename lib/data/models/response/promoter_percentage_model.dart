class PromoterPercentage {
  final int? id;
  final String level;
  final num viewsPercentage;
  final num newUserPercentage;
  final num shortPurchasePercentage;
  final num moviePercentage;
  final num seriesPercentage;
  final num shortPercentage;
  final num musicPercentage;
  final DateTime? createdDate;
  final bool active;

  const PromoterPercentage({
    this.id,
    required this.level,
    required this.viewsPercentage,
    required this.newUserPercentage,
    required this.shortPurchasePercentage,
    required this.moviePercentage,
    required this.seriesPercentage,
    required this.shortPercentage,
    required this.musicPercentage,
    this.createdDate,
    this.active = false,
  });

  factory PromoterPercentage.fromJson(Map<String, dynamic> json) {
    final rateJson = json['promotersPercentageRate'];
    final rate = rateJson is Map ? Map<String, dynamic>.from(rateJson) : json;

    return PromoterPercentage(
      id: _readInt(rate['id']),
      level: _readString(
        json['level'] ??
            rate['level'] ??
            rate['promoterLevel'] ??
            rate['promoter_level'] ??
            rate['promoterType'] ??
            rate['typeOfPromoters'],
      ),
      viewsPercentage: _readNum(
        rate['viewsPercentage'] ??
            rate['viewPercentage'] ??
            rate['viewsPercent'] ??
            rate['views'] ??
            rate['contentPercentage'],
      ),
      newUserPercentage: _readNum(
        rate['newUserPercentage'] ??
            rate['newUserPercent'] ??
            rate['userPercentage'] ??
            rate['newUser'] ??
            rate['userOnboardingPercentage'],
      ),
      shortPurchasePercentage: _readNum(rate['shortPurchasePercentage']),
      moviePercentage: _readNum(rate['moviePercentage']),
      seriesPercentage: _readNum(rate['seriesPercentage']),
      shortPercentage: _readNum(rate['shortPercentage']),
      musicPercentage: _readNum(rate['musicPercentage']),
      createdDate: _readDate(
        rate['createdDate'] ??
            rate['createdAt'] ??
            rate['date'] ??
            rate['updatedDate'],
      ),
      active: rate['active'] == true,
    );
  }

  bool matchesLevel(String value) {
    final current = _normalizeLevel(level);
    final target = _normalizeLevel(value);
    return current == target || current == '$target level promoter';
  }

  static String _normalizeLevel(String value) {
    return value.trim().toLowerCase().replaceAll('_', ' ');
  }

  static String _readString(dynamic value) {
    return (value ?? '').toString().trim();
  }

  static int? _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse((value ?? '').toString());
  }

  static num _readNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse((value ?? '0').toString()) ?? 0;
  }

  static DateTime? _readDate(dynamic value) {
    if (value == null) return null;
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return DateTime.tryParse(value.toString());
  }
}
