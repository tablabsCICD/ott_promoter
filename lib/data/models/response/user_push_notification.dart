class UserPushNotification {
  final int? id;
  final String title;
  final String message;
  final String? priority;
  final String? notificationType;
  final String? deliveryStatus;
  final DateTime? sentDateTime;
  final DateTime? createdDate;
  final DateTime? openedAt;
  final DateTime? readAt;
  final String? attachmentUrl;
  final List<dynamic> attachments;

  const UserPushNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.priority,
    required this.notificationType,
    required this.deliveryStatus,
    required this.sentDateTime,
    required this.createdDate,
    required this.openedAt,
    required this.readAt,
    required this.attachmentUrl,
    required this.attachments,
  });

  bool get isRead => readAt != null || openedAt != null;
  bool get hasAttachment =>
      attachmentUrl?.trim().isNotEmpty == true || attachments.isNotEmpty;
  DateTime? get displayDate => sentDateTime ?? createdDate;

  factory UserPushNotification.fromJson(Map<String, dynamic> json) {
    return UserPushNotification(
      id: _int(json['id']),
      title: _text(json['notificationTitle'], 'Notification'),
      message: _text(
        json['messageDescription'],
        'No notification details available.',
      ),
      priority: json['priority']?.toString(),
      notificationType: json['notificationType']?.toString(),
      deliveryStatus: json['deliveryStatus']?.toString(),
      sentDateTime: _date(json['sentDateTime']),
      createdDate: _date(json['createdDate']),
      openedAt: _date(json['openedAt']),
      readAt: _date(json['readAt']),
      attachmentUrl: json['attachmentUrl']?.toString(),
      attachments:
          json['attachments'] is List ? List<dynamic>.from(json['attachments']) : const [],
    );
  }
}

class UserNotificationPageData {
  final List<UserPushNotification> content;
  final int number;
  final int size;
  final int totalPages;
  final int totalElements;
  final int numberOfElements;
  final bool first;
  final bool last;

  const UserNotificationPageData({
    required this.content,
    required this.number,
    required this.size,
    required this.totalPages,
    required this.totalElements,
    required this.numberOfElements,
    required this.first,
    required this.last,
  });

  factory UserNotificationPageData.fromJson(Map<String, dynamic> json) {
    final raw = json['content'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((item) => UserPushNotification.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList()
        : <UserPushNotification>[];
    final number = _int(json['number']) ?? 0;
    final totalPages = _int(json['totalPages']) ?? 0;
    return UserNotificationPageData(
      content: items,
      number: number,
      size: _int(json['size']) ?? 20,
      totalPages: totalPages,
      totalElements: _int(json['totalElements']) ?? items.length,
      numberOfElements: _int(json['numberOfElements']) ?? items.length,
      first: json['first'] == true || number == 0,
      last: json['last'] == true || totalPages == 0 || number + 1 >= totalPages,
    );
  }
}

String _text(dynamic value, String fallback) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}

int? _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

DateTime? _date(dynamic value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : DateTime.tryParse(text)?.toLocal();
}
