class PromoterSettlementReport {
  final String message;
  final bool success;
  final String transactionId;
  final List<PromoterReportField> metrics;
  final List<PromoterReportSection> sections;
  final List<PromoterReportSection> promoterCards;
  final List<PromoterReportField> finalSummary;

  const PromoterSettlementReport({
    required this.message,
    required this.success,
    required this.transactionId,
    required this.metrics,
    required this.sections,
    required this.promoterCards,
    required this.finalSummary,
  });

  factory PromoterSettlementReport.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : Map<String, dynamic>.from(json);
    return PromoterSettlementReport(
      message: json['message']?.toString() ?? '',
      success: json['success'] != false,
      transactionId: (data['transactionId'] ?? data['id'] ?? '').toString(),
      metrics: _fields(data['metrics']),
      sections: _sections(data['sections']),
      promoterCards: _sections(data['promoterCards']),
      finalSummary: _fields(data['finalSummary']),
    );
  }

  bool get isEmpty =>
      metrics.isEmpty &&
      sections.isEmpty &&
      promoterCards.isEmpty &&
      finalSummary.isEmpty;
}

class PromoterReportSection {
  final String title;
  final List<PromoterReportField> fields;

  const PromoterReportSection({required this.title, required this.fields});
}

class PromoterReportField {
  final String label;
  final String value;
  final String? type;

  const PromoterReportField({
    required this.label,
    required this.value,
    this.type,
  });
}

List<PromoterReportSection> _sections(dynamic raw) {
  if (raw is Map) {
    return raw.entries
        .map((entry) => PromoterReportSection(
              title: _humanize(entry.key.toString()),
              fields: _fields(entry.value),
            ))
        .where((section) => section.fields.isNotEmpty)
        .toList();
  }
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) {
        final map = Map<String, dynamic>.from(item);
        return PromoterReportSection(
          title: (map['title'] ?? map['label'] ?? map['name'] ?? 'Details')
              .toString(),
          fields: _fields(map['fields'] ?? map['items'] ?? map['data'] ?? map),
        );
      })
      .where((section) => section.fields.isNotEmpty)
      .toList();
}

List<PromoterReportField> _fields(dynamic raw) {
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    if ((map['label'] ?? map['title'] ?? map['name']) != null &&
        (map.containsKey('value') || map.containsKey('amount'))) {
      final field = PromoterReportField(
        label: (map['label'] ?? map['title'] ?? map['name']).toString(),
        value: _display(map['value'] ?? map['amount']),
        type: map['type']?.toString(),
      );
      return _isPromoterSafe(field) ? [field] : const [];
    }
    return map.entries
        .where((entry) => !_structuralKeys.contains(entry.key.toString()))
        .map((entry) {
          if (_isScalar(entry.value)) {
            return PromoterReportField(
              label: _humanize(entry.key.toString()),
              value: _display(entry.value),
            );
          }
          if (entry.value is Map) {
            final nested = Map<String, dynamic>.from(entry.value as Map);
            return PromoterReportField(
              label: (nested['label'] ??
                      nested['title'] ??
                      _humanize(entry.key.toString()))
                  .toString(),
              value: _display(nested['value'] ?? nested['amount']),
              type: nested['type']?.toString(),
            );
          }
          return null;
        })
        .whereType<PromoterReportField>()
        .where(_isPromoterSafe)
        .toList();
  }
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) {
        final map = Map<String, dynamic>.from(item);
        return PromoterReportField(
          label: (map['label'] ?? map['title'] ?? map['name'] ?? '').toString(),
          value: _display(map['value'] ?? map['amount'] ?? map['displayValue']),
          type: map['type']?.toString(),
        );
      })
      .where((field) => field.label.isNotEmpty && _isPromoterSafe(field))
      .toList();
}

bool _isScalar(dynamic value) =>
    value == null || value is String || value is num || value is bool;

String _display(dynamic value) =>
    value == null || '$value'.trim().isEmpty ? 'N/A' : value.toString();

String _humanize(String value) {
  final upper = value.trim().toUpperCase();
  if (upper == 'INFLUENCER_PROMOTER' ||
      upper == 'PROMOTER_INFLUENCER' ||
      upper == 'INFLUENCER') {
    return 'Influencer Promoter';
  }
  return value
      .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .replaceAll('_', ' ')
      .split(' ')
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

bool _isPromoterSafe(PromoterReportField field) {
  final label = field.label.toLowerCase();
  const blocked = [
    'admin',
    'internal margin',
    'media house',
    'secret',
    'password',
    'payment credential',
    'bank account',
  ];
  return !blocked.any(label.contains);
}

const _structuralKeys = {
  'title',
  'label',
  'name',
  'fields',
  'items',
  'data',
  'metrics',
  'sections',
  'promoterCards',
  'finalSummary',
};

class PromoterSettlementReportException implements Exception {
  final int? statusCode;
  final String message;

  const PromoterSettlementReportException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
