class UserContentItem {
  final int? id;
  final String title;
  final String type;
  final String status;
  final String source;
  final num? amount;
  final dynamic date;
  final String? couponCode;
  final String? invoiceUrl;

  const UserContentItem({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.source,
    required this.amount,
    required this.date,
    this.couponCode,
    this.invoiceUrl,
  });

  factory UserContentItem.fromJson(
    Map<String, dynamic> json, {
    required String source,
    required String fallbackType,
  }) {
    final content = _contentMap(json);
    final type = _text(
          json['type'],
          content['type'],
          content['contentType'],
          fallbackType,
        ) ??
        fallbackType;

    return UserContentItem(
      id: _intValue(json['id'] ?? content['id']),
      title: _text(
            content['title'],
            content['name'],
            content['movieName'],
            content['seriesName'],
            content['shortName'],
            content['musicName'],
            json['title'],
            json['name'],
          ) ??
          _fallbackTitle(fallbackType, source, json),
      type: _titleCase(type),
      status: _text(
            content['approvalStatus'],
            json['approvalStatus'],
            json['paymentStatus'],
            json['status'],
            json.containsKey('active')
                ? (json['active'] == true ? 'Active' : 'Inactive')
                : null,
          ) ??
          'Unknown',
      source: source,
      amount: _numValue(
        json['price'] ??
            json['totalPaid'] ??
            json['amount'] ??
            json['paidAmount'] ??
            content['price'],
      ),
      date: json['createdDate'] ??
          json['purchaseDate'] ??
          json['giftDate'] ??
          json['dateFrom'] ??
          content['createdDate'] ??
          content['uploadDateTime'],
      couponCode: _text(json['couponCode']),
      invoiceUrl: _text(json['invoiceUrl']),
    );
  }

  static Map<String, dynamic> _contentMap(Map<String, dynamic> json) {
    const contentKeys = [
      'movie',
      'series',
      'short',
      'music',
      'content',
      'miniSeries',
      'webSeries',
    ];

    for (final key in contentKeys) {
      final value = json[key];
      if (value is Map<String, dynamic>) return value;
    }

    return json;
  }

  static String? _text(Object? first, [Object? second, Object? third, Object? fourth, Object? fifth, Object? sixth, Object? seventh, Object? eighth]) {
    for (final value in [first, second, third, fourth, fifth, sixth, seventh, eighth]) {
      final text = value?.toString().trim();
      if (text != null && text.isNotEmpty) return text;
    }
    return null;
  }

  static int? _intValue(Object? value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  static num? _numValue(Object? value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static String _titleCase(String value) {
    final text = value.trim();
    if (text.isEmpty) return 'N/A';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  static String _fallbackTitle(
    String fallbackType,
    String source,
    Map<String, dynamic> json,
  ) {
    final contentId = json['movieId'] ??
        json['seriesId'] ??
        json['shortId'] ??
        json['musicId'] ??
        json['contentId'];
    final label = source == 'Gifted' ? 'Gift' : 'Purchase';
    if (contentId != null) return '${_titleCase(fallbackType)} $label #$contentId';
    return '${_titleCase(fallbackType)} $label';
  }
}
