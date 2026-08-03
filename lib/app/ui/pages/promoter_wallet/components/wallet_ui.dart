import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final NumberFormat walletCurrency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

Widget walletSection({required ThemeData theme, required String title, required Widget child, Widget? action}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.canvasColor.withValues(alpha: .14))),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.canvasColor)), const Spacer(), if (action != null) action]),
    const SizedBox(height: 10), child,
  ]),
);

InputDecoration walletInputDecoration(
  ThemeData theme, {
  required String label,
  IconData? prefixIcon,
}) =>
    InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, color: theme.colorScheme.primary),
      filled: true,
      fillColor: theme.colorScheme.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
    );

Widget walletDetailRow(
  ThemeData theme,
  String label,
  Widget value, {
  IconData? icon,
}) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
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
