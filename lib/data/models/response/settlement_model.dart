class SettlementResponse {
  final String message;
  final bool success;
  final List<SettlementRecord> data;

  SettlementResponse({
    required this.message,
    required this.success,
    required this.data,
  });

  factory SettlementResponse.fromJson(Map<String, dynamic> json) {
    return SettlementResponse(
      message: json['message'] ?? '',
      success: json['success'] ?? false,
      data: (json['data'] as List<dynamic>)
          .map((e) => SettlementRecord.fromJson(e))
          .toList(),
    );
  }
}

class SettlementRecord {
  final String? transactionId;
  final int startDate;
  final int endDate;
  final num grossRevenue;
  final num taxDeduction;
  final num netRevenue;
  final num ottPlatformSharePercentage;
  final num ottPlatformRevenueShare;
  final num mediaHouseSharePercentage;
  final num mediaHouseRevenueShare;
  final int totalPurchases;
  final int totalUniqueMoviesSold;
  final Map<String, int> listOfMoviesSold;
  final String mostPurchasedMovie;

  SettlementRecord({
    this.transactionId,
    required this.startDate,
    required this.endDate,
    required this.grossRevenue,
    required this.taxDeduction,
    required this.netRevenue,
    required this.ottPlatformSharePercentage,
    required this.ottPlatformRevenueShare,
    required this.mediaHouseSharePercentage,
    required this.mediaHouseRevenueShare,
    required this.totalPurchases,
    required this.totalUniqueMoviesSold,
    required this.listOfMoviesSold,
    required this.mostPurchasedMovie,
  });

  factory SettlementRecord.fromJson(Map<String, dynamic> json) {
    return SettlementRecord(
      transactionId: json['transactionId'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      grossRevenue: json['grossRevenue'],
      taxDeduction: json['taxDeduction'],
      netRevenue: json['netRevenue'],
      ottPlatformSharePercentage: json['ottPlatformSharePercentage'],
      ottPlatformRevenueShare: json['ottPlatformRevenueShare'],
      mediaHouseSharePercentage: json['mediaHouseSharePercentage'],
      mediaHouseRevenueShare: json['mediaHouseRevenueShare'],
      totalPurchases: json['totalPurchases'],
      totalUniqueMoviesSold: json['totalUniqueMoviesSold'],
      listOfMoviesSold: Map<String, int>.from(json['listOfMoviesSold']),
      mostPurchasedMovie: json['mostPurchasedMovie'] ?? '',
    );
  }
}
