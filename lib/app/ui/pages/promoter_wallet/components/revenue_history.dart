import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/network/promoter_wallet_service.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/wallet_ui.dart';
import 'package:share_plus/share_plus.dart';

class RevenueHistorySection extends StatefulWidget {
  final WalletPageResult<RevenueRecord>? result;
  final bool isLoading;
  final String? error;
  final String status;
  final DateTimeRange? dateRange;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onStatus;
  final ValueChanged<DateTimeRange?> onDateRange;
  final ValueChanged<int> onPage;
  final VoidCallback onRetry;
  const RevenueHistorySection(
      {super.key,
      required this.result,
      required this.isLoading,
      required this.error,
      required this.status,
      required this.dateRange,
      required this.onSearch,
      required this.onStatus,
      required this.onDateRange,
      required this.onPage,
      required this.onRetry});
  @override
  State<RevenueHistorySection> createState() => _RevenueHistorySectionState();
}

class _RevenueHistorySectionState extends State<RevenueHistorySection> {
  int? sortColumn;
  bool ascending = true;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final records = [...?widget.result?.content];
    _sort(records);
    return walletSection(
        theme: theme,
        title: 'Revenue History',
        action: IconButton(
            tooltip: 'Export CSV',
            onPressed: records.isEmpty ? null : () => _export(records),
            icon: Icon(Icons.download_rounded, color: theme.primaryColor)),
        child: Column(children: [
          _filters(theme),
          const SizedBox(height: 10),
          if (widget.error != null)
            walletError(
                theme: theme, message: widget.error!, onRetry: widget.onRetry)
          else if (widget.isLoading)
            const SizedBox(
                height: 220, child: Center(child: CircularProgressIndicator()))
          else if (records.isEmpty)
            _empty(theme)
          else
            _table(records),
          if (widget.result != null && widget.error == null) _pagination(theme)
        ]));
  }

  Widget _filters(ThemeData theme) => Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
                width: 230,
                child: TextField(
                    onChanged: widget.onSearch,
                    decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: theme.canvasColor,
                        ),
                        hintText: 'Search user or plan',
                        isDense: true,
                        border: OutlineInputBorder()))),
            SizedBox(
                width: 145,
                child: DropdownButtonFormField<String>(
                    value: widget.status,
                    isDense: true,
                    decoration: const InputDecoration(
                        labelText: 'Status', border: OutlineInputBorder()),
                    items: const ['ALL', 'PENDING', 'CREDITED', 'WITHDRAWN']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) => widget.onStatus(v ?? 'ALL'))),
            OutlinedButton.icon(
                onPressed: () async {
                  final range = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDateRange: widget.dateRange);
                  if (range != null) widget.onDateRange(range);
                },
                icon: const Icon(Icons.date_range),
                label: Text(widget.dateRange == null
                    ? 'Date range'
                    : '${DateFormat('dd MMM').format(widget.dateRange!.start)} - ${DateFormat('dd MMM').format(widget.dateRange!.end)}')),
            if (widget.dateRange != null)
              IconButton(
                  tooltip: 'Clear date range',
                  onPressed: () => widget.onDateRange(null),
                  icon: const Icon(Icons.clear)),
          ]);
  Widget _table(List<RevenueRecord> records) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
          sortColumnIndex: sortColumn,
          sortAscending: ascending,
          columns: [
            _column('Date & Time', 0),
            _column('User Name', 1),
            _column('Subscription/Plan Name', 2),
            _column('Amount Paid', 3),
            _column('Promoter %', 4),
            _column('Revenue Earned', 5),
            const DataColumn(label: Text('Status')),
          ],
          rows: records
              .map((r) => DataRow(cells: [
                    DataCell(Text(r.date)),
                    DataCell(Text(r.userName)),
                    DataCell(Text(r.planName)),
                    DataCell(Text(walletCurrency.format(r.amountPaid))),
                    DataCell(
                        Text('${r.promoterPercentage.toStringAsFixed(2)}%')),
                    DataCell(Text(walletCurrency.format(r.revenueEarned))),
                    DataCell(statusChip(r.status))
                  ]))
              .toList()));
  DataColumn _column(String text, int index) => DataColumn(
      label: Text(text),
      onSort: (_, asc) => setState(() {
            sortColumn = index;
            ascending = asc;
          }));
  void _sort(List<RevenueRecord> rows) {
    if (sortColumn == null) return;
    int cmp(Comparable a, Comparable b) =>
        ascending ? a.compareTo(b) : b.compareTo(a);
    rows.sort((a, b) {
      switch (sortColumn) {
        case 0:
          return cmp(a.date, b.date);
        case 1:
          return cmp(a.userName, b.userName);
        case 2:
          return cmp(a.planName, b.planName);
        case 3:
          return cmp(a.amountPaid, b.amountPaid);
        case 4:
          return cmp(a.promoterPercentage, b.promoterPercentage);
        default:
          return cmp(a.revenueEarned, b.revenueEarned);
      }
    });
  }

  Widget _pagination(ThemeData theme) {
    final r = widget.result!;
    return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text('${r.totalElements} records',
              style: TextStyle(color: theme.canvasColor.withValues(alpha: .7))),
          IconButton(
              onPressed: r.page > 0 ? () => widget.onPage(r.page - 1) : null,
              icon: const Icon(Icons.chevron_left)),
          Text('Page ${r.totalPages == 0 ? 0 : r.page + 1} of ${r.totalPages}'),
          IconButton(
              onPressed: r.page + 1 < r.totalPages
                  ? () => widget.onPage(r.page + 1)
                  : null,
              icon: const Icon(Icons.chevron_right))
        ]));
  }

  Widget _empty(ThemeData theme) => Padding(
      padding: const EdgeInsets.all(32),
      child: Text('No revenue records found.',
          style: TextStyle(color: theme.canvasColor.withValues(alpha: .7))));
  void _export(List<RevenueRecord> rows) {
    final csv = StringBuffer(
        'Date & Time,User Name,Subscription/Plan Name,Amount Paid,Promoter Percentage,Revenue Earned,Status\n');
    for (final r in rows) {
      csv.writeln(
          '${_csv(r.date)},${_csv(r.userName)},${_csv(r.planName)},${r.amountPaid},${r.promoterPercentage},${r.revenueEarned},${_csv(r.status)}');
    }
    Share.share(csv.toString(), subject: 'Filmytell revenue history.csv');
  }

  String _csv(String value) => '"${value.replaceAll('"', '""')}"';
}
