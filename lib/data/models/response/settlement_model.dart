class SettlementResponse {
  final String message;
  final bool success;
  final List<SettlementRecord> data;
  final int page;
  final int totalPages;
  final int totalElements;
  final bool hasNext;
  final bool first;
  final bool last;
  final int size;
  final int numberOfElements;

  const SettlementResponse({
    required this.message,
    required this.success,
    required this.data,
    this.page = 0,
    this.totalPages = 1,
    this.totalElements = 0,
    this.hasNext = false,
    this.first = true,
    this.last = true,
    this.size = 10,
    this.numberOfElements = 0,
  });

  factory SettlementResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final dataMap = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};
    final rawRecords = rawData is List
        ? rawData
        : dataMap['content'] ??
            dataMap['settlements'] ??
            dataMap['records'] ??
            const <dynamic>[];
    final records = rawRecords is List
        ? rawRecords
            .whereType<Map>()
            .map((item) => SettlementRecord.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList()
        : <SettlementRecord>[];
    final page = _readInt(dataMap['number'] ?? dataMap['page'] ?? json['page']);
    final totalPages = _readInt(
      dataMap['totalPages'] ?? json['totalPages'],
      fallback: records.isEmpty ? 0 : 1,
    );

    return SettlementResponse(
      message: (json['message'] ?? '').toString(),
      success: json['success'] != false,
      data: records,
      page: page,
      totalPages: totalPages,
      totalElements: _readInt(
        dataMap['totalElements'] ?? json['totalElements'],
        fallback: records.length,
      ),
      hasNext: dataMap['last'] is bool
          ? dataMap['last'] == false
          : page + 1 < totalPages,
      first: dataMap['first'] == true || page == 0,
      last:
          dataMap['last'] == true || totalPages == 0 || page + 1 >= totalPages,
      size: _readInt(dataMap['size'], fallback: 10),
      numberOfElements: _readInt(
        dataMap['numberOfElements'],
        fallback: records.length,
      ),
    );
  }
}

class SettlementRecord {
  final String? transactionId;
  final int startDate;
  final int endDate;
  final int totalTransactions;
  final num grossRevenue;
  final num baseAmount;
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

  final int? promoterId;
  final String promoterLevel;
  final String settlementPeriod;
  final int settlementDate;
  final String status;
  final num gstCharges;
  final num platformCharges;
  final num commissionPercentage;
  final num commissionAmount;
  final num tds;
  final num settlementPlatformCharges;
  final num otherDeductions;
  final num amountAfterTds;
  final num finalPayableAmount;
  final num? apiTotalDeductions;
  final List<SettlementTransaction> transactions;

  const SettlementRecord({
    this.transactionId,
    this.startDate = 0,
    this.endDate = 0,
    this.totalTransactions = 0,
    this.grossRevenue = 0,
    this.baseAmount = 0,
    this.taxDeduction = 0,
    this.netRevenue = 0,
    this.ottPlatformSharePercentage = 0,
    this.ottPlatformRevenueShare = 0,
    this.mediaHouseSharePercentage = 0,
    this.mediaHouseRevenueShare = 0,
    this.totalPurchases = 0,
    this.totalUniqueMoviesSold = 0,
    this.listOfMoviesSold = const {},
    this.mostPurchasedMovie = '',
    this.promoterId,
    this.promoterLevel = '',
    this.settlementPeriod = 'Weekly',
    this.settlementDate = 0,
    this.status = 'Pending',
    this.gstCharges = 0,
    this.platformCharges = 0,
    this.commissionPercentage = 0,
    this.commissionAmount = 0,
    this.tds = 0,
    this.settlementPlatformCharges = 0,
    this.otherDeductions = 0,
    this.amountAfterTds = 0,
    this.finalPayableAmount = 0,
    this.apiTotalDeductions,
    this.transactions = const [],
  });

  factory SettlementRecord.fromJson(Map<String, dynamic> json) {
    final customerPayment = _readNum(json['customerPayment'] ??
        json['totalRevenue'] ??
        json['grossRevenue']);
    final baseAmount = _readNum(json['baseAmount']);
    final gst = _readNum(json['gstAmount'] ??
        json['gstCharges'] ??
        json['gst'] ??
        json['taxDeduction']);
    final gatewayCharges = _readNum(json['gatewayCharges'] ??
        json['customerPlatformCharges'] ??
        json['platformChargesBeforeCommission'] ??
        json['platformCharges']);
    final net = _readOptionalNum(json['netRevenue']) ??
        customerPayment - gst - gatewayCharges;
    final percentage = _readNum(json['promoterCommissionPercentage'] ??
        json['promoterCommissionPercent'] ??
        json['commissionPercentage'] ??
        json['commissionRate'] ??
        json['promoterPercentage'] ??
        json['promoterSharePercentage']);
    final calculatedCommission = net * percentage / 100;
    final commission = _readOptionalNum(json['promoterGrossAmount'] ??
            json['promoterCommission'] ??
            json['commissionAmount'] ??
            json['promoterRevenueShare'] ??
            json['promoterShare'] ??
            json['commissionEarned']) ??
        calculatedCommission;
    final tds = _readNum(json['tdsAmount'] ?? json['tds']);
    final amountAfterTds = _readOptionalNum(json['amountAfterTds']) ??
        commission - tds;
    final settlementPlatform = _readNum(json['payoutCharge'] ??
        json['settlementPlatformCharges'] ??
        json['promoterPlatformCharges'] ??
        json['platformSettlementCharges']);
    final apiDeductions = _readOptionalNum(json['totalDeductions']);
    final legacyOther = _readDeductionTotal(json['otherDeductions'] ??
        json['otherDeduction'] ??
        json['deductions']);
    final other = apiDeductions == null
        ? legacyOther
        : apiDeductions - tds - settlementPlatform;
    final payable = _readOptionalNum(json['finalPayableAmount'] ??
            json['netPayableAmount'] ??
            json['netPayable'] ??
            json['payableAmount']) ??
        amountAfterTds - settlementPlatform - other;
    final rawTransactions = json['transactions'] ??
        json['transactionBreakdown'] ??
        json['purchaseTransactions'] ??
        const <dynamic>[];

    return SettlementRecord(
      transactionId:
          (json['settlementId'] ?? json['transactionId'] ?? json['id'])
              ?.toString(),
      startDate: _readMillis(json['startDate'] ?? json['periodStartDate']),
      endDate: _readMillis(json['endDate'] ?? json['periodEndDate']),
      totalTransactions: _readInt(
          json['totalTransactions'] ?? json['transactionCount']),
      grossRevenue: customerPayment,
      baseAmount: baseAmount,
      taxDeduction: gst,
      netRevenue: net,
      ottPlatformSharePercentage: _readNum(json['ottPlatformSharePercentage']),
      ottPlatformRevenueShare: _readNum(json['ottPlatformRevenueShare']),
      mediaHouseSharePercentage: _readNum(json['mediaHouseSharePercentage']),
      mediaHouseRevenueShare: _readNum(json['mediaHouseRevenueShare']),
      totalPurchases: _readInt(json['totalPurchases'] ??
          json['totalTransactions'] ??
          json['transactionCount']),
      totalUniqueMoviesSold: _readInt(json['totalUniqueMoviesSold']),
      listOfMoviesSold: _readMovieMap(json['listOfMoviesSold']),
      mostPurchasedMovie: (json['mostPurchasedMovie'] ?? '').toString(),
      promoterId: _readOptionalInt(
        json['promoterId'] is Map
            ? json['promoterId']['id']
            : json['promoterId'] ??
                (json['promoter'] is Map ? json['promoter']['id'] : null),
      ),
      promoterLevel: (json['promoterLevel'] ??
              json['level'] ??
              (json['promoter'] is Map ? json['promoter']['level'] : null) ??
              '')
          .toString(),
      settlementPeriod:
          (json['settlementPeriod'] ?? json['periodType'] ?? 'Weekly')
              .toString(),
      settlementDate: _readMillis(json['settlementDate'] ??
          json['processedDate'] ??
          json['paymentDate'] ??
          json['endDate']),
      status:
          (json['settlementStatus'] ?? json['status'] ?? 'Pending').toString(),
      gstCharges: gst,
      platformCharges: gatewayCharges,
      commissionPercentage: percentage,
      commissionAmount: commission,
      tds: tds,
      settlementPlatformCharges: settlementPlatform,
      otherDeductions: other,
      amountAfterTds: amountAfterTds,
      finalPayableAmount: payable,
      apiTotalDeductions: apiDeductions,
      transactions: rawTransactions is List
          ? rawTransactions
              .whereType<Map>()
              .map((item) => SettlementTransaction.fromJson(
                    Map<String, dynamic>.from(item),
                    defaultCommissionPercentage: percentage,
                  ))
              .toList()
          : const [],
    );
  }

  num get totalDeductions =>
      apiTotalDeductions ?? tds + settlementPlatformCharges + otherDeductions;

  num get customerPayment => grossRevenue;
  num get gstAmount => gstCharges;
  num get gatewayCharges => platformCharges;
  num get promoterCommissionPercentage => commissionPercentage;
  num get promoterGrossAmount => commissionAmount;
  num get tdsAmount => tds;
  num get payoutCharge => settlementPlatformCharges;
}

class SettlementTransaction {
  final String transactionId;
  final String customerName;
  final String contentTitle;
  final int purchaseDate;
  final num customerPayment;
  final num gst;
  final num platformCharges;
  final num netRevenue;
  final num commissionEarned;

  const SettlementTransaction({
    required this.transactionId,
    required this.customerName,
    required this.contentTitle,
    required this.purchaseDate,
    required this.customerPayment,
    required this.gst,
    required this.platformCharges,
    required this.netRevenue,
    required this.commissionEarned,
  });

  factory SettlementTransaction.fromJson(
    Map<String, dynamic> json, {
    required num defaultCommissionPercentage,
  }) {
    final payment = _readNum(
        json['customerPayment'] ?? json['amount'] ?? json['grossRevenue']);
    final gst =
        _readNum(json['gst'] ?? json['gstCharges'] ?? json['gstAmount']);
    final platform = _readNum(json['platformCharges']);
    final net =
        _readOptionalNum(json['netRevenue']) ?? payment - gst - platform;
    final percentage = _readNum(json['commissionPercentage'] ??
        json['promoterCommissionPercentage'] ??
        defaultCommissionPercentage);

    return SettlementTransaction(
      transactionId: (json['transactionId'] ?? json['id'] ?? 'N/A').toString(),
      customerName:
          (json['customerName'] ?? json['userName'] ?? 'N/A').toString(),
      contentTitle:
          (json['contentTitle'] ?? json['movieTitle'] ?? json['title'] ?? 'N/A')
              .toString(),
      purchaseDate:
          _readMillis(json['purchaseDate'] ?? json['transactionDate']),
      customerPayment: payment,
      gst: gst,
      platformCharges: platform,
      netRevenue: net,
      commissionEarned: _readOptionalNum(
              json['commissionEarned'] ?? json['commissionAmount']) ??
          net * percentage / 100,
    );
  }
}

num _readNum(dynamic value) => _readOptionalNum(value) ?? 0;

num? _readOptionalNum(dynamic value) {
  if (value is num) return value;
  if (value == null) return null;
  return num.tryParse(value.toString().replaceAll(',', '').trim());
}

int _readInt(dynamic value, {int fallback = 0}) =>
    _readOptionalInt(value) ?? fallback;

int? _readOptionalInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse((value ?? '').toString());
}

int _readMillis(dynamic value) {
  if (value is num) {
    final number = value.toInt();
    return number > 0 && number < 100000000000 ? number * 1000 : number;
  }
  final parsed = DateTime.tryParse((value ?? '').toString());
  return parsed?.millisecondsSinceEpoch ?? 0;
}

Map<String, int> _readMovieMap(dynamic value) {
  if (value is! Map) return const {};
  return value.map(
    (key, count) => MapEntry(key.toString(), _readInt(count)),
  );
}

num _readDeductionTotal(dynamic value) {
  final direct = _readOptionalNum(value);
  if (direct != null) return direct;
  if (value is List) {
    return value.fold<num>(
      0,
      (sum, item) =>
          sum +
          (item is Map
              ? _readNum(item['amount'] ?? item['value'])
              : _readNum(item)),
    );
  }
  if (value is Map) {
    return value.values.fold<num>(0, (sum, item) => sum + _readNum(item));
  }
  return 0;
}
