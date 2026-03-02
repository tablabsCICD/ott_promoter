import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/access_control_provider.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20approval%20page/PromoterApprovalPage.dart';
import 'package:provider/provider.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accessControlProvider = Provider.of<AccessControlProvider>(context);
    // Temporary mapping: show promoter approvals in Notifications.
    return accessControlProvider.canApprovePromoters
        ? PromoterApprovalPage(
            showAppBar: true,
            appBarTitle: 'Notifications',
          )
        : Scaffold(
            appBar: AppBar(
              centerTitle: true,
              backgroundColor: theme.primaryColor,
              foregroundColor: Colors.white,
              title: Text(
                "Notifications",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.notifications_off, size: 80, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    'No Pending Approvals',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
  }
}
