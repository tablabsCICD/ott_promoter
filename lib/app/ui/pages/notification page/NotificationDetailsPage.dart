import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/data/models/response/user_push_notification.dart';

class NotificationDetailsPage extends StatelessWidget {
  final UserPushNotification notification;

  const NotificationDetailsPage({
    super.key,
    required this.notification,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Notification Details'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Card(
              elevation: 0,
              color: theme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: theme.canvasColor.withValues(alpha: 0.14),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor:
                              theme.primaryColor.withValues(alpha: 0.12),
                          child: Icon(
                            _icon(notification),
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notification.title,
                                style: TextStyle(
                                  color: theme.canvasColor,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _date(notification.displayDate),
                                style: TextStyle(
                                  color: theme.canvasColor
                                      .withValues(alpha: 0.62),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _readBadge(theme),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      notification.message,
                      style: TextStyle(
                        color: theme.canvasColor,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const Divider(height: 34),
                    _detailRow(
                      theme,
                      'Notification type',
                      _value(notification.notificationType),
                    ),
                    _detailRow(
                      theme,
                      'Priority',
                      _value(notification.priority),
                    ),
                    _detailRow(
                      theme,
                      'Delivery status',
                      _value(notification.deliveryStatus),
                    ),
                    _detailRow(
                      theme,
                      'Sent date',
                      _date(notification.sentDateTime),
                    ),
                    if (notification.createdDate != null)
                      _detailRow(
                        theme,
                        'Created date',
                        _date(notification.createdDate),
                      ),
                    if (notification.readAt != null)
                      _detailRow(
                        theme,
                        'Read at',
                        _date(notification.readAt),
                      ),
                    if (notification.openedAt != null)
                      _detailRow(
                        theme,
                        'Opened at',
                        _date(notification.openedAt),
                      ),
                    if (notification.hasAttachment) ...[
                      const Divider(height: 30),
                      Row(
                        children: [
                          Icon(Icons.attach_file, color: theme.primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            'Attachment available',
                            style: TextStyle(
                              color: theme.canvasColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _readBadge(ThemeData theme) {
    final read = notification.isRead;
    final color = read ? Colors.green : theme.primaryColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        read ? 'Read' : 'Unread',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _detailRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: theme.canvasColor.withValues(alpha: 0.65),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: theme.canvasColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _value(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? 'Not available' : text;
  }

  String _date(DateTime? date) => date == null
      ? 'Date unavailable'
      : DateFormat('dd MMM yyyy, h:mm a').format(date);

  IconData _icon(UserPushNotification item) {
    final value = '${item.title} ${item.notificationType}'.toLowerCase();
    if (value.contains('wallet credited')) {
      return Icons.account_balance_wallet;
    }
    if (value.contains('wallet debited')) return Icons.money_off;
    if (value.contains('payment successful')) {
      return Icons.check_circle_outline;
    }
    if (value.contains('purchase successful')) {
      return Icons.shopping_bag_outlined;
    }
    if (value.contains('login successful')) {
      return Icons.verified_user_outlined;
    }
    return Icons.notifications_outlined;
  }
}
