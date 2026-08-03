import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/network/promoter_wallet_service.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/wallet_ui.dart';

class WithdrawalHistorySection extends StatelessWidget {
  final WalletPageResult<WithdrawalRecord>? result;
  final bool isLoading;
  final String? error;
  final String status;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onStatus;
  final ValueChanged<int> onPage;
  final VoidCallback onRetry;
  const WithdrawalHistorySection(
      {super.key,
      required this.result,
      required this.isLoading,
      required this.error,
      required this.status,
      required this.onSearch,
      required this.onStatus,
      required this.onPage,
      required this.onRetry});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    final rows = result?.content ?? const <WithdrawalRecord>[];
    return walletSection(
        theme: theme,
        title: 'Withdrawal History',
        child: Column(children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            SizedBox(
                width: isMobile ? double.infinity : 230,
                child: TextField(
                    onChanged: onSearch,
                    decoration: walletInputDecoration(
                      theme,
                      label: 'Search bank account',
                      prefixIcon: Icons.search,
                    ))),
            SizedBox(
                width: isMobile ? double.infinity : 145,
                child: DropdownButtonFormField<String>(
                    key: ValueKey(status),
                    initialValue: status,
                    isDense: true,
                    isExpanded: true,
                    dropdownColor: theme.colorScheme.surface,
                    iconEnabledColor: theme.colorScheme.primary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    decoration:
                        walletInputDecoration(theme, label: 'Status'),
                    items: const [
                      'ALL',
                      'PENDING',
                      'APPROVED',
                      'REJECTED',
                      'PAID'
                    ]
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) => onStatus(v ?? 'ALL')))
          ]),
          const SizedBox(height: 10),
          if (error != null)
            walletError(theme: theme, message: error!, onRetry: onRetry)
          else if (isLoading)
            const SizedBox(
                height: 180, child: Center(child: CircularProgressIndicator()))
          else if (rows.isEmpty)
            Padding(
                padding: const EdgeInsets.all(32),
                child: Text('No withdrawal requests found.',
                    style: TextStyle(
                        color: theme.canvasColor.withValues(alpha: .7))))
          else if (isMobile)
            ...rows.map((record) => _mobileCard(theme, record))
          else
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Request Date')),
                      DataColumn(label: Text('Amount')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Bank Account'))
                    ],
                    rows: rows
                        .map((r) => DataRow(cells: [
                              DataCell(Text(r.requestDate)),
                              DataCell(Text(walletCurrency.format(r.amount))),
                              DataCell(statusChip(r.status)),
                              DataCell(Text(r.bankAccount))
                            ]))
                        .toList())),
          if (result != null && error == null) _pagination(theme)
        ]));
  }

  Widget _mobileCard(ThemeData theme, WithdrawalRecord record) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          children: [
            walletDetailRow(
              theme,
              'Amount',
              Text(
                walletCurrency.format(record.amount),
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: Icons.payments_outlined,
            ),
            walletDetailRow(theme, 'Status', statusChip(record.status)),
            walletDetailRow(
              theme,
              'Request date',
              Text(record.requestDate, textAlign: TextAlign.right),
            ),
            walletDetailRow(
              theme,
              'Bank account',
              Text(record.bankAccount, textAlign: TextAlign.right),
            ),
          ],
        ),
      );

  Widget _pagination(ThemeData theme) {
    final r = result!;
    return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
          Text('${r.totalElements} records',
              style: TextStyle(color: theme.canvasColor.withValues(alpha: .7))),
          IconButton(
              onPressed: r.page > 0 ? () => onPage(r.page - 1) : null,
              icon: const Icon(Icons.chevron_left)),
          Text('Page ${r.totalPages == 0 ? 0 : r.page + 1} of ${r.totalPages}'),
          IconButton(
              onPressed:
                  r.page + 1 < r.totalPages ? () => onPage(r.page + 1) : null,
              icon: const Icon(Icons.chevron_right))
        ]));
  }
}
