import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/settlement_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/help%20support%20page/HelpSupportPage.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/SettlementDetailsPage.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:provider/provider.dart';

class SettlementPage extends StatefulWidget {
  const SettlementPage({super.key});

  @override
  State<SettlementPage> createState() => _SettlementPageState();
}

class _SettlementPageState extends State<SettlementPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData(false));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData(bool showSuccess) async {
    await context
        .read<SettlementProvider>()
        .fetchSettlementRecords(page: 0, initial: true);
    if (!mounted || !showSuccess) return;
    final provider = context.read<SettlementProvider>();
    if (provider.errorMessage == null) {
      CustomToast.show(context, 'Settlement data refreshed.', isSuccess: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.primaryColor,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HelpSupportPage()),
        ),
        child: const Icon(Icons.message_rounded, color: Colors.white),
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Settlements'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Consumer<SettlementProvider>(
        builder: (context, provider, _) {
          final filtered = _applySearch(provider.records);
          return RefreshIndicator(
            onRefresh: () => _loadData(false),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  sliver: SliverToBoxAdapter(child: _header(theme)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverToBoxAdapter(child: _search(theme)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverToBoxAdapter(
                    child: _summary(theme, provider),
                  ),
                ),
                ..._content(theme, provider, filtered),
                const SliverPadding(padding: EdgeInsets.only(bottom: 90)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(ThemeData theme) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            theme.primaryColor.withValues(alpha: 0.16),
            theme.cardColor,
          ]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
        ),
        child: Row(children: [
          Icon(Icons.receipt_long_rounded, color: theme.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Settlement Center',
                    style: TextStyle(
                        color: theme.canvasColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('Your settlement cycles, commission, and payments',
                    style: TextStyle(
                        color: theme.canvasColor.withValues(alpha: 0.7),
                        fontSize: 12)),
              ],
            ),
          ),
        ]),
      );

  Widget _search(ThemeData theme) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
        ),
        child: CustomTextField(
          controller: _searchController,
          hintText: 'Search by settlement ID, period, status, or date...',
          textInputType: TextInputType.text,
          prefixIcon: Icon(
            Icons.search,
            color: theme.canvasColor,
          ),
          isValidator: false,
          onValueChange: (_) => setState(() {}),
        ),
      );

  Widget _summary(ThemeData theme, SettlementProvider provider) {
    final records = provider.records;
    final payable = records.fold<num>(
        0, (total, record) => total + record.finalPayableAmount);
    final items = [
      ('Total settlements', '${provider.totalElements}', Icons.list_alt_rounded),
      (
        'Current page',
        provider.totalPages == 0 ? '0' : '${provider.currentPage + 1}',
        Icons.menu_book_outlined
      ),
      ('Total pages', '${provider.totalPages}', Icons.layers_outlined),
      (
        'Records displayed',
        '${provider.numberOfElements}',
        Icons.format_list_numbered
      ),
      (
        'Payable amount on this page',
        _currency(payable),
        Icons.account_balance_wallet_outlined
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth >= 900
          ? (constraints.maxWidth - 30) / 4
          : constraints.maxWidth >= 560
              ? (constraints.maxWidth - 10) / 2
              : constraints.maxWidth;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: items
            .map((item) => Container(
                  width: width,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: theme.canvasColor.withValues(alpha: 0.14)),
                  ),
                  child: Row(children: [
                    Icon(item.$3, color: theme.primaryColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.$1,
                              style: TextStyle(
                                  color:
                                      theme.canvasColor.withValues(alpha: 0.65),
                                  fontSize: 12)),
                          Text(item.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: theme.canvasColor,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ]),
                ))
            .toList(),
      );
    });
  }

  List<Widget> _content(
    ThemeData theme,
    SettlementProvider provider,
    List<SettlementRecord> records,
  ) {
    if (provider.isLoading) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
              child: CircularProgressIndicator(color: theme.primaryColor)),
        ),
      ];
    }
    if (provider.errorMessage != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _state(
            theme,
            icon: Icons.cloud_off_rounded,
            title: 'Could not load settlements',
            message: provider.errorMessage!,
            action: FilledButton.icon(
              onPressed: () => _loadData(false),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ),
        ),
      ];
    }
    if (provider.records.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _state(
            theme,
            icon: Icons.receipt_long_outlined,
            title: 'No settlements found',
            message: _searchController.text.trim().isEmpty
                ? 'Your completed settlements will appear here.'
                : 'No settlement matches your search.',
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverLayoutBuilder(builder: (context, constraints) {
          final columns = constraints.crossAxisExtent >= 1000
              ? 3
              : constraints.crossAxisExtent >= 650
                  ? 2
                  : 1;
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 310,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _settlementCard(theme, records[index]),
              childCount: records.length,
            ),
          );
        }),
      ),
      if (provider.totalElements > 0)
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: _pagination(theme, provider),
          ),
        ),
    ];
  }

  Widget _pagination(ThemeData theme, SettlementProvider provider) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DropdownButton<int>(
          value: provider.pageSize,
          dropdownColor: theme.cardColor,
          onChanged: provider.isPageLoading
              ? null
              : (value) {
                  if (value != null) provider.changePageSize(value);
                },
          items: const [10, 20, 50, 100]
              .map((size) => DropdownMenuItem(
                    value: size,
                    child: Text('$size per page'),
                  ))
              .toList(),
        ),
        IconButton(
          tooltip: 'Previous page',
          onPressed: provider.first || provider.isPageLoading
              ? null
              : () => provider.goToPage(provider.currentPage - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          provider.totalPages == 0
              ? 'Page 0 of 0'
              : 'Page ${provider.currentPage + 1} of ${provider.totalPages} '
                  '(${provider.numberOfElements} records)',
          style: TextStyle(color: theme.canvasColor),
        ),
        IconButton(
          tooltip: 'Next page',
          onPressed: provider.last || provider.isPageLoading
              ? null
              : () => provider.goToPage(provider.currentPage + 1),
          icon: const Icon(Icons.chevron_right),
        ),
        if (provider.isPageLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: theme.primaryColor,
            ),
          ),
      ],
    );
  }

  Widget _settlementCard(ThemeData theme, SettlementRecord record) {
    return Card(
      elevation: 0,
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SettlementDetailsPage(settlement: record),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(record.transactionId ?? 'N/A',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.w800)),
                ),
                _status(theme, record.status),
              ]),
              const SizedBox(height: 12),
              _cardRow(theme, 'Period', record.settlementPeriod),
              _cardRow(theme, 'Settlement Date', _date(record.settlementDate)),
              _cardRow(theme, 'Transactions', '${record.totalPurchases}'),
              _cardRow(theme, 'Customer Payment', _currency(record.grossRevenue)),
              _cardRow(theme, 'Net Revenue', _currency(record.netRevenue)),
              _cardRow(theme, 'Promoter Commission',
                  _currency(record.commissionAmount)),
              _cardRow(theme, 'Total Deductions',
                  _currency(record.totalDeductions)),
              const Spacer(),
              Divider(color: theme.canvasColor.withValues(alpha: 0.12)),
              Row(children: [
                Expanded(
                  child: Text('Final Payable Amount',
                      style: TextStyle(
                          color: theme.canvasColor,
                          fontWeight: FontWeight.w700)),
                ),
                Text(_currency(record.finalPayableAmount),
                    style: TextStyle(
                        color: theme.primaryColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w900)),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: theme.primaryColor),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardRow(ThemeData theme, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: theme.canvasColor.withValues(alpha: 0.65),
                      fontSize: 12))),
          Flexible(
              child: Text(value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      color: theme.canvasColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600))),
        ]),
      );

  Widget _status(ThemeData theme, String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(30)),
      child: Text(status,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _state(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
  }) =>
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: theme.primaryColor),
              const SizedBox(height: 12),
              Text(title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: theme.canvasColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: theme.canvasColor.withValues(alpha: 0.7))),
              if (action != null) ...[const SizedBox(height: 16), action],
            ],
          ),
        ),
      );

  List<SettlementRecord> _applySearch(List<SettlementRecord> source) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return source;
    return source.where((record) {
      return (record.transactionId ?? '').toLowerCase().contains(query) ||
          record.settlementPeriod.toLowerCase().contains(query) ||
          record.status.toLowerCase().contains(query) ||
          record.promoterLevel.toLowerCase().contains(query) ||
          _date(record.settlementDate).toLowerCase().contains(query);
    }).toList();
  }

  String _currency(num value) =>
      NumberFormat.currency(
        locale: 'en_IN',
        symbol: '\u20b9',
        decimalDigits: 4,
      ).format(value);

  String _date(int millis) {
    if (millis <= 0) return 'N/A';
    return DateFormat('dd MMM yyyy, hh:mm a')
        .format(DateTime.fromMillisecondsSinceEpoch(millis).toLocal());
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'completed':
      case 'settled':
        return Colors.green;
      case 'failed':
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
