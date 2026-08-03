import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/network/promoter_wallet_service.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/wallet_ui.dart';

class WalletSummarySection extends StatelessWidget {
  final WalletSummary? summary;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  const WalletSummarySection({super.key, required this.summary, required this.isLoading, required this.error, required this.onRetry});

  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (error != null) return walletSection(theme: theme, title: 'Wallet Summary', child: walletError(theme: theme, message: error!, onRetry: onRetry));
    final cards = [
      ('Wallet Balance', summary?.walletBalance, Icons.account_balance_wallet_outlined),
      ('Total Revenue Earned', summary?.totalRevenue, Icons.trending_up_rounded),
      ('Total Withdrawn', summary?.totalWithdrawn, Icons.payments_outlined),
      ('Pending Amount', summary?.pendingAmount, Icons.hourglass_top_rounded),
    ];
    return walletSection(theme: theme, title: 'Wallet Summary', child: LayoutBuilder(builder: (_, box) {
      final width = box.maxWidth < 360
          ? box.maxWidth
          : box.maxWidth < 620
              ? (box.maxWidth - 8) / 2
              : 250.0;
      return Wrap(spacing: 8, runSpacing: 8, children: cards.map((item) => SizedBox(width: width, height: 112, child: _card(theme, item.$1, item.$2, item.$3))).toList());
    }));
  }
  Widget _card(ThemeData theme, String title, double? value, IconData icon) => Container(
    padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.canvasColor.withValues(alpha: .12))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: theme.primaryColor, size: 19), const Spacer(), if (isLoading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))]),
      const Spacer(), Text(title, style: TextStyle(color: theme.canvasColor, fontWeight: FontWeight.w600)), const SizedBox(height: 4),
      if (isLoading) Container(height: 24, width: 110, decoration: BoxDecoration(color: theme.canvasColor.withValues(alpha: .10), borderRadius: BorderRadius.circular(4))) else FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(walletCurrency.format(value ?? 0), style: TextStyle(color: theme.primaryColor, fontSize: 21, fontWeight: FontWeight.bold))),
    ]),
  );
}
