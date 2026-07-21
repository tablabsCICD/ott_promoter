import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/notification_provider.dart';
import 'package:promoter_ott/app/ui/pages/notification%20page/NotificationDetailsPage.dart';
import 'package:promoter_ott/data/models/response/user_push_notification.dart';
import 'package:provider/provider.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().load(page: 0, initial: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (_, provider, __) => IconButton(
              tooltip: 'Refresh notifications',
              onPressed: provider.initialLoading || provider.refreshing
                  ? null
                  : provider.refresh,
              icon: provider.refreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.initialLoading) {
            return Center(
              child: CircularProgressIndicator(color: theme.primaryColor),
            );
          }
          if (provider.error != null) {
            return _errorState(theme, provider);
          }
          if (provider.notifications.isEmpty) {
            return _emptyState(theme);
          }

          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: Column(
              children: [
                _summary(theme, provider),
                Expanded(
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    itemCount: provider.notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) => _notificationCard(
                      theme,
                      provider.notifications[index],
                    ),
                  ),
                ),
                _pagination(theme, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _summary(ThemeData theme, NotificationProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${provider.totalElements} notifications',
              style: TextStyle(
                color: theme.canvasColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (provider.currentPageUnreadCount > 0)
            Text(
              '${provider.currentPageUnreadCount} unread on this page',
              style: TextStyle(color: theme.primaryColor, fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _notificationCard(
    ThemeData theme,
    UserPushNotification notification,
  ) {
    final unread = !notification.isRead;
    return Semantics(
      label: unread ? 'Unread notification' : 'Read notification',
      child: Card(
        margin: EdgeInsets.zero,
        elevation: unread ? 2 : 0,
        color: unread ? theme.cardColor : theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: unread
                ? theme.canvasColor.withValues(alpha: 0.12)
                : theme.canvasColor.withValues(alpha: 0.12),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NotificationDetailsPage(
                notification: notification,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: theme.primaryColor.withValues(alpha: 0.12),
                  child: Icon(_icon(notification), color: theme.primaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                color: theme.canvasColor,
                                fontWeight:
                                    unread ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                          ),
                          if (unread)
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: theme.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        notification.message,
                        style: TextStyle(
                          color: theme.canvasColor.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 10,
                        runSpacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _date(notification.displayDate),
                            style: TextStyle(
                              color: theme.canvasColor.withValues(alpha: 0.58),
                              fontSize: 12,
                            ),
                          ),
                          if (_showPriority(notification.priority))
                            _badge(
                              notification.priority!,
                              _priorityColor(notification.priority!),
                            ),
                          if (notification.hasAttachment)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.attach_file,
                                    size: 15, color: theme.primaryColor),
                                const SizedBox(width: 2),
                                Text('Attachment',
                                    style: TextStyle(
                                        color: theme.primaryColor,
                                        fontSize: 12)),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pagination(ThemeData theme, NotificationProvider provider) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            DropdownButton<int>(
              value: provider.pageSize,
              dropdownColor: theme.cardColor,
              onChanged: provider.pageLoading
                  ? null
                  : (value) {
                      if (value != null) provider.changePageSize(value);
                    },
              items: const [10, 20, 50]
                  .map((size) => DropdownMenuItem(
                        value: size,
                        child: Text('$size per page'),
                      ))
                  .toList(),
            ),
            IconButton(
              tooltip: 'Previous page',
              onPressed: provider.first || provider.pageLoading
                  ? null
                  : () => provider.goToPage(provider.pageNo - 1),
              icon: const Icon(Icons.chevron_left),
            ),
            Text('Page ${provider.pageNo + 1} of ${provider.totalPages}'),
            IconButton(
              tooltip: 'Next page',
              onPressed: provider.last || provider.pageLoading
                  ? null
                  : () => provider.goToPage(provider.pageNo + 1),
              icon: const Icon(Icons.chevron_right),
            ),
            if (provider.pageLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.primaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.w700)),
      );

  Widget _emptyState(ThemeData theme) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none, size: 72, color: theme.primaryColor),
            const SizedBox(height: 12),
            const Text('No notifications yet.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            const Text('Your latest updates will appear here.'),
          ],
        ),
      );

  Widget _errorState(ThemeData theme, NotificationProvider provider) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 62, color: theme.primaryColor),
              const SizedBox(height: 12),
              Text(provider.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () =>
                    provider.load(page: provider.pageNo, initial: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );

  String _date(DateTime? date) => date == null
      ? 'Date unavailable'
      : DateFormat('dd MMM yyyy, h:mm a').format(date);

  bool _showPriority(String? priority) =>
      priority != null && ['HIGH', 'URGENT'].contains(priority.toUpperCase());

  Color _priorityColor(String priority) =>
      priority.toUpperCase() == 'URGENT' ? Colors.red : Colors.deepOrange;

  IconData _icon(UserPushNotification notification) {
    final value =
        '${notification.title} ${notification.notificationType}'.toLowerCase();
    if (value.contains('wallet credited')) return Icons.account_balance_wallet;
    if (value.contains('wallet debited')) return Icons.money_off;
    if (value.contains('payment successful')) return Icons.check_circle_outline;
    if (value.contains('purchase successful'))
      return Icons.shopping_bag_outlined;
    if (value.contains('login successful')) return Icons.verified_user_outlined;
    return Icons.notifications_outlined;
  }
}
