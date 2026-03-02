import 'package:flutter/material.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20approval%20page/PromoterApprovalPage.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Temporary mapping: show promoter approvals in Notifications.
    return const PromoterApprovalPage(
      showAppBar: true,
      appBarTitle: 'Notifications',
    );
  }
}
