import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/settlement_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/help%20support%20page/HelpSupportPage.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class SettlementPage extends StatefulWidget {
  const SettlementPage({super.key});

  @override
  State<SettlementPage> createState() => _SettlementPageState();
}

class _SettlementPageState extends State<SettlementPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _errorToastShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData(showToast: false);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool showToast = true}) async {
    await context.read<SettlementProvider>().fetchSettlementRecords();
    if (!mounted || !showToast) return;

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
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Consumer<SettlementProvider>(
        builder: (context, provider, _) {
          final records = provider.records;
          final filteredRecords = _applySearch(records, _searchController.text);

          if (provider.errorMessage != null && !_errorToastShown) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _errorToastShown = true;
              CustomToast.show(context, provider.errorMessage!,
                  isSuccess: false);
            });
          }
          if (provider.errorMessage == null) {
            _errorToastShown = false;
          }

          return RefreshIndicator(
            onRefresh: () => _loadData(showToast: false),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme),
                  const SizedBox(height: 10),
                  _buildSearch(theme),
                  const SizedBox(height: 10),
                  _buildSummary(theme, records),
                  const SizedBox(height: 12),
                  _buildContent(theme, provider, filteredRecords),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.primaryColor.withValues(alpha: 0.12),
            theme.cardColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long_rounded, color: theme.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settlement Center',
                  style: TextStyle(
                    color: theme.canvasColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Review settlement cycles, revenue, and purchase metrics',
                  style: TextStyle(
                    color: theme.canvasColor.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: CustomTextField(
        controller: _searchController,
        hintText: 'Search by transaction id, movie, or date...',
        textInputType: TextInputType.text,
        prefixIcon: const Icon(Icons.search),
        isValidator: false,
        onValueChange: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildSummary(ThemeData theme, List<SettlementRecord> records) {
    final totalNetRevenue =
        records.fold<num>(0, (sum, item) => sum + item.netRevenue);
    final totalPurchases =
        records.fold<int>(0, (sum, item) => sum + item.totalPurchases);

    final cards = [
      _SummaryData('Total Settlements', '${records.length}', Icons.list_alt),
      _SummaryData(
          'Total Net Revenue', _currency(totalNetRevenue), Icons.payments),
      _SummaryData('Total Purchases', '$totalPurchases', Icons.shopping_cart),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: cards
          .map(
            (item) => Container(
              width: ResponsiveWidget.isMobile(context) ? double.infinity : 250,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.canvasColor.withValues(alpha: 0.14),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(item.icon, color: theme.primaryColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: TextStyle(
                            color: theme.canvasColor.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.value,
                          style: TextStyle(
                            color: theme.canvasColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildContent(
    ThemeData theme,
    SettlementProvider provider,
    List<SettlementRecord> filteredRecords,
  ) {
    if (provider.isLoading) {
      return Container(
        width: double.infinity,
        height: 240,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
        ),
        child: CircularProgressIndicator(color: theme.primaryColor),
      );
    }

    if (filteredRecords.isEmpty) {
      return Container(
        width: double.infinity,
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
        ),
        child: Text(
          'No settlement records found',
          style: TextStyle(color: theme.canvasColor.withValues(alpha: 0.8)),
        ),
      );
    }

    return ResponsiveWidget.isMobile(context)
        ? _buildMobileCards(theme, filteredRecords)
        : _buildTable(theme, filteredRecords);
  }

  Widget _buildMobileCards(ThemeData theme, List<SettlementRecord> records) {
    return Column(
      children: records.map((r) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      r.transactionId ?? 'N/A',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    _currency(r.netRevenue),
                    style: TextStyle(
                      color: theme.canvasColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${_date(r.startDate)}  to  ${_date(r.endDate)}',
                style: TextStyle(
                  color: theme.canvasColor.withValues(alpha: 0.75),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(theme, 'Gross ${_currency(r.grossRevenue)}'),
                  _chip(theme, 'Tax ${_currency(r.taxDeduction)}'),
                  _chip(theme, 'Purchases ${r.totalPurchases}'),
                  _chip(theme,
                      'Top ${r.mostPurchasedMovie.isEmpty ? 'N/A' : r.mostPurchasedMovie}'),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTable(ThemeData theme, List<SettlementRecord> records) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 26,
          headingRowColor:
              WidgetStatePropertyAll(theme.scaffoldBackgroundColor),
          dataRowMinHeight: 48,
          columns: [
            _col(theme, 'Transaction ID'),
            _col(theme, 'Period'),
            _col(theme, 'Gross'),
            _col(theme, 'Tax'),
            _col(theme, 'Net'),
            _col(theme, 'Purchases'),
            _col(theme, 'Top Movie'),
          ],
          rows: records
              .map(
                (r) => DataRow(cells: [
                  DataCell(Text(r.transactionId ?? 'N/A')),
                  DataCell(Text('${_date(r.startDate)} - ${_date(r.endDate)}')),
                  DataCell(Text(_currency(r.grossRevenue))),
                  DataCell(Text(_currency(r.taxDeduction))),
                  DataCell(Text(_currency(r.netRevenue))),
                  DataCell(Text('${r.totalPurchases}')),
                  DataCell(Text(r.mostPurchasedMovie.isEmpty
                      ? 'N/A'
                      : r.mostPurchasedMovie)),
                ]),
              )
              .toList(),
        ),
      ),
    );
  }

  DataColumn _col(ThemeData theme, String label) {
    return DataColumn(
      label: Text(
        label,
        style: TextStyle(
          color: theme.primaryColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _chip(ThemeData theme, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: theme.primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  List<SettlementRecord> _applySearch(
      List<SettlementRecord> source, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return source;

    return source.where((r) {
      final id = (r.transactionId ?? '').toLowerCase();
      final movie = r.mostPurchasedMovie.toLowerCase();
      final start = _date(r.startDate).toLowerCase();
      final end = _date(r.endDate).toLowerCase();
      return id.contains(q) ||
          movie.contains(q) ||
          start.contains(q) ||
          end.contains(q);
    }).toList();
  }

  String _currency(num value) {
    return NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(value);
  }

  String _date(int millis) {
    try {
      return DateFormat('dd MMM yyyy').format(
        DateTime.fromMillisecondsSinceEpoch(millis),
      );
    } catch (_) {
      return 'N/A';
    }
  }
}

class _SummaryData {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryData(this.label, this.value, this.icon);
}
