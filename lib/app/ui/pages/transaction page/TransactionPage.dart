import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/transactionProvider.dart';
import 'package:promoter_ott/app/widgets/CustomLineGraph.dart';
import 'package:promoter_ott/data/models/response/userTransactionResponse.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'PromoterSettlementReportPage.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  String _range = 'W';
  String _status = 'ALL';
  String _contentType = 'ALL';
  int _page = 0;
  int _pageSize = 10;
  final Set<int> _openingReportIds = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  Future<void> _loadInitial() async {
    final provider = context.read<TransactionProvider>();
    await Future.wait([
      provider.fetchUserTransactions('', status: '', type: ''),
      provider.fetchChart(isWeek: true),
      provider.fetchSummary(),
    ]);
  }

  Future<void> _changeGraphRange({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (startDate != null && endDate != null && startDate.isAfter(endDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Start date cannot be after end date.')),
      );
      return;
    }
    setState(() => _range = range);
    await context.read<TransactionProvider>().fetchChart(
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          startDate: startDate,
          endDate: endDate,
        );
  }

  void _resetFilters() {
    final provider = context.read<TransactionProvider>();
    setState(() {
      _status = 'ALL';
      _contentType = 'ALL';
      _page = 0;
      _range = 'W';
    });
    provider.fetchUserTransactions('', status: '', type: '');
    provider.searchController.clear();
    provider.fetchChart(isWeek: true);
  }

  Future<void> _applyFilters() async {
    setState(() => _page = 0);
    await context.read<TransactionProvider>().fetchUserTransactions(
          context.read<TransactionProvider>().searchController.text.trim(),
          status: _status == 'ALL' ? '' : _status,
          type: _contentType == 'ALL' ? '' : _contentType,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;
    return Scaffold(
      body: Consumer<TransactionProvider>(
        builder: (_, provider, __) => RefreshIndicator(
          onRefresh: _loadInitial,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(theme),
                const SizedBox(height: 20),
                _summaryCards(theme, provider),
                const SizedBox(height: 20),
                _chart(theme, provider),
                const SizedBox(height: 20),
                _transactionSection(theme, provider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(ThemeData theme) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Transactions',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.primaryColor,
                    )),
                const SizedBox(height: 4),
                Text('Your promoter earnings and customer purchases',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.hintColor)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadInitial,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      );

  Widget _summaryCards(ThemeData theme, TransactionProvider provider) {
    final currency =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    final count = NumberFormat.decimalPattern('en_IN');
    final values = [
      (
        'Total Users',
        count.format(provider.summary.totalUsers),
        Icons.people_alt_outlined
      ),
      (
        'Net Revenue',
        currency.format(provider.summary.promoterGrossAmount),
        Icons.payments_outlined
      ),
      (
        'Total Payable Amount',
        currency.format(provider.summary.finalPayableAmount),
        Icons.account_balance_wallet_outlined
      ),
      (
        'Total Transactions',
        count.format(provider.summary.totalTransactions),
        Icons.receipt_long_outlined
      ),
      (
        'Total Purchases',
        count.format(provider.summary.totalPurchases),
        Icons.shopping_bag_outlined
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(builder: (_, constraints) {
          final columns = constraints.maxWidth >= 1200
              ? 5
              : constraints.maxWidth >= 720
                  ? 3
                  : constraints.maxWidth >= 420
                      ? 2
                      : 1;
          final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: values
                .map((item) => SizedBox(
                      width: width,
                      height: 112,
                      child: _summaryCard(theme, item.$1, item.$2, item.$3,
                          provider.isLoadingSummary),
                    ))
                .toList(),
          );
        }),
        if (provider.summaryError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              Expanded(
                child: Text(provider.summaryError!,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.error)),
              ),
              TextButton.icon(
                onPressed: provider.fetchSummary,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Retry'),
              ),
            ]),
          ),
      ],
    );
  }

  Widget _summaryCard(ThemeData theme, String label, String value,
      IconData icon, bool loading) {
    return Card(
      color: theme.cardColor,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: loading
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: theme.primaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall),
                      const SizedBox(height: 6),
                      Text(value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ]),
      ),
    );
  }

  Widget _chart(ThemeData theme, TransactionProvider provider) => Card(
        color: theme.cardColor,
        margin: EdgeInsets.zero,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: SizedBox(
          height: 430,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: provider.isLoadingChart
                ? const Center(child: CircularProgressIndicator())
                : provider.chartError != null
                    ? _errorState(
                        provider.chartError!,
                        () => provider.fetchChart(
                            isWeek: _range == 'W',
                            isMonth: _range == 'M',
                            isYear: _range == 'Y'))
                    : provider.chartData.isEmpty
                        ? _errorState(
                            'No graph data available for the selected period.',
                            () => provider.fetchChart(
                              isWeek: _range == 'W',
                              isMonth: _range == 'M',
                              isYear: _range == 'Y',
                            ),
                          )
                        : CustomLineGraph(
                            title: 'Promoter Incentive',
                            yAxisLabel: 'Incentive',
                            graphData: provider.chartData,
                            metrics: const ['value'],
                            isWeek: _range == 'W',
                            isMonth: _range == 'M',
                            isYear: _range == 'Y',
                            showTotal: true,
                            onRangeSelected: _changeGraphRange,
                          ),
          ),
        ),
      );

  Widget _transactionSection(ThemeData theme, TransactionProvider provider) {
    final filtered = provider.filteredUserTransactionList.where((item) {
      final statusMatches = _status == 'ALL' ||
          (item.status ?? '').toLowerCase() == _status.toLowerCase();
      final typeMatches = _contentType == 'ALL' ||
          (item.movie?.type ?? '').toLowerCase() == _contentType.toLowerCase();
      return statusMatches && typeMatches;
    }).toList();
    final totalPages =
        filtered.isEmpty ? 1 : (filtered.length / _pageSize).ceil();
    if (_page >= totalPages) _page = totalPages - 1;
    final start = _page * _pageSize;
    final visible = filtered.skip(start).take(_pageSize).toList();
    return Card(
      color: theme.cardColor,
      margin: EdgeInsets.zero,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: .45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  Icon(Icons.receipt_long_outlined, color: theme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Transaction Details',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Text('${filtered.length} transactions found',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.hintColor)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: theme.dividerColor.withValues(alpha: .35)),
            ),
            child: Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 320,
                    child: TextField(
                      controller: provider.searchController,
                      decoration: InputDecoration(
                        hintText: 'Search transactions, users or content',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: provider.searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: provider.clearSearch),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                      ),
                    ),
                  ),
                  _dropdown(theme, 'Payment status', _status,
                      const ['ALL', 'Paid', 'Unpaid', 'Cancelled'], (value) {
                    if (value == null) return;
                    setState(() {
                      _status = value;
                      _page = 0;
                    });
                    _applyFilters();
                  }),
                  _dropdown(theme, 'Content type', _contentType, const [
                    'ALL',
                    'MOVIE',
                    'SERIES',
                    'MINI SERIES',
                    "SHORT FILM"
                  ], (value) {
                    if (value == null) return;
                    setState(() {
                      _contentType = value;
                      _page = 0;
                    });
                    _applyFilters();
                  }),
                  FilledButton.icon(
                    onPressed:
                        provider.isLoadingTransactions ? null : _applyFilters,
                    icon: const Icon(Icons.filter_alt_outlined),
                    label: const Text('Apply Filters'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _resetFilters,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset Filters'),
                  ),
                ]),
          ),
          const SizedBox(height: 16),
          if (provider.isLoadingTransactions)
            const SizedBox(
                height: 220, child: Center(child: CircularProgressIndicator()))
          else if (provider.transactionError != null)
            SizedBox(
                height: 220,
                child: _errorState(
                    provider.transactionError!,
                    () => provider.fetchUserTransactions(
                          provider.searchController.text,
                          status: _status == 'ALL' ? '' : _status,
                          type: _contentType == 'ALL' ? '' : _contentType,
                        )))
          else if (visible.isEmpty)
            const SizedBox(
                height: 180,
                child: Center(child: Text('No transaction data found.')))
          else
            _table(theme, visible),
          const SizedBox(height: 12),
          _pagination(filtered.length, totalPages),
        ]),
      ),
    );
  }

  Widget _dropdown(ThemeData theme, String label, String value,
          List<String> items, ValueChanged<String?> onChanged) =>
      SizedBox(
        width: 200,
        child: DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: theme.cardColor,
          iconEnabledColor: theme.primaryColor,
          borderRadius: BorderRadius.circular(12),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(color: theme.primaryColor),
              prefixIcon: Icon(
                label == 'Payment status'
                    ? Icons.payment_outlined
                    : Icons.movie_filter_outlined,
                color: theme.primaryColor,
                size: 20,
              ),
              filled: true,
              fillColor: theme.cardColor,
              isDense: true,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                    color: theme.dividerColor.withValues(alpha: .65)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: theme.primaryColor, width: 1.5),
              )),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      );

  Widget _table(ThemeData theme, List<UserTransactionData> rows) {
    final money =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    final date = DateFormat('dd MMM yyyy, hh:mm a');
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor.withValues(alpha: .5)),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: theme.textTheme.labelLarge?.copyWith(
            color: theme.primaryColor,
            fontWeight: FontWeight.w700,
          ),
          dataTextStyle: theme.textTheme.bodyMedium,
          dividerThickness: .6,
          horizontalMargin: 18,
          columnSpacing: 28,
          headingRowColor: WidgetStatePropertyAll(theme.cardColor),
          columns: const [
            DataColumn(label: Text('Transaction ID')),
            DataColumn(label: Text('Customer')),
            DataColumn(label: Text('Content Title')),
            DataColumn(label: Text('Content Type')),
            DataColumn(label: Text('Transaction Date')),
            DataColumn(label: Text('Transaction Amount')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Action')),
          ],
          rows: rows
              .map((item) => DataRow(cells: [
                    DataCell(Text('TXN${item.id ?? ''}')),
                    DataCell(SizedBox(
                        width: 170,
                        child: Text(_customerName(item),
                            overflow: TextOverflow.ellipsis))),
                    DataCell(SizedBox(
                        width: 180,
                        child: Text(item.movie?.title ?? '—',
                            overflow: TextOverflow.ellipsis))),
                    DataCell(Text(item.movie?.type ?? '—')),
                    DataCell(Text(item.dateFrom == null
                        ? '—'
                        : date.format(DateTime.fromMillisecondsSinceEpoch(
                            item.dateFrom!)))),
                    DataCell(Text(
                        money.format(item.price ?? item.movie?.price ?? 0))),
                    DataCell(_statusBadge(
                      theme,
                      item.status ?? (item.active == true ? 'Active' : '--'),
                    )),
                    DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        tooltip: 'View Settlement Report',
                        icon: _openingReportIds.contains(item.id)
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(
                                Icons.description_outlined,
                                color: theme.canvasColor,
                              ),
                        onPressed: item.id == null ||
                                _openingReportIds.contains(item.id)
                            ? null
                            : () => _openSettlementReport(item.id!),
                      ),
                      IconButton(
                          tooltip: 'Share',
                          icon: Icon(
                            Icons.share_outlined,
                            color: theme.canvasColor,
                          ),
                          onPressed: () => Share.share(
                              'Transaction TXN${item.id}\nContent: ${item.movie?.title ?? 'N/A'}\nAmount: ${money.format(item.price ?? item.movie?.price ?? 0)}')),
                    ])),
                  ]))
              .toList(),
        ),
      ),
    );
  }

  String _customerName(UserTransactionData item) {
    final name =
        '${item.user?.firstName ?? ''} ${item.user?.lastName ?? ''}'.trim();
    return name.isNotEmpty ? name : 'User ${item.user?.id ?? '—'}';
  }

  Future<void> _openSettlementReport(int transactionId) async {
    if (_openingReportIds.contains(transactionId)) return;
    setState(() => _openingReportIds.add(transactionId));
    try {
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            PromoterSettlementReportPage(transactionId: transactionId),
      ));
    } finally {
      if (mounted) setState(() => _openingReportIds.remove(transactionId));
    }
  }

  Widget _statusBadge(ThemeData theme, String status) {
    final normalized = status.toLowerCase();
    final color = normalized == 'paid'
        ? Colors.green
        : normalized == 'cancelled'
            ? theme.colorScheme.error
            : normalized == 'unpaid'
                ? Colors.orange
                : theme.primaryColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Text(
        status,
        style: theme.textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _pagination(int total, int totalPages) => Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('$total records'),
          DropdownButton<int>(
              value: _pageSize,
              items: const [10, 25, 50]
                  .map((size) => DropdownMenuItem(
                      value: size, child: Text('$size / page')))
                  .toList(),
              onChanged: (size) => setState(() {
                    _pageSize = size!;
                    _page = 0;
                  })),
          IconButton(
              onPressed: _page == 0 ? null : () => setState(() => _page--),
              icon: const Icon(Icons.chevron_left)),
          Text('Page ${_page + 1} of $totalPages'),
          IconButton(
              onPressed: _page + 1 >= totalPages
                  ? null
                  : () => setState(() => _page++),
              icon: const Icon(Icons.chevron_right)),
        ],
      );

  Widget _errorState(String message, VoidCallback retry) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, size: 36),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry')),
        ]),
      );
}
