import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final NumberFormat walletCurrency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

Widget walletSection({required ThemeData theme, required String title, required Widget child, Widget? action}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.canvasColor.withValues(alpha: .14))),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.canvasColor)), const Spacer(), if (action != null) action]),
    const SizedBox(height: 10), child,
  ]),
);

Widget walletError({required ThemeData theme, required String message, required VoidCallback onRetry}) => Center(
  child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.error_outline, color: theme.primaryColor, size: 32), const SizedBox(height: 8),
    Text(message, textAlign: TextAlign.center, style: TextStyle(color: theme.canvasColor)),
    const SizedBox(height: 8), OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
  ])),
);

Color walletStatusColor(String status) {
  switch (status.toUpperCase()) {
    case 'CREDITED': case 'APPROVED': case 'PAID': return Colors.green;
    case 'PENDING': return Colors.orange;
    case 'WITHDRAWN': return Colors.blue;
    case 'REJECTED': return Colors.red;
    default: return Colors.grey;
  }
}

Widget statusChip(String status) => Chip(
  label: Text(status.isEmpty ? '--' : status, style: TextStyle(color: walletStatusColor(status), fontWeight: FontWeight.w600, fontSize: 12)),
  backgroundColor: walletStatusColor(status).withValues(alpha: .12),
  side: BorderSide.none,
  visualDensity: VisualDensity.compact,
  padding: EdgeInsets.zero,
);
