import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/transactionProvider.dart';
import 'package:promoter_ott/data/models/response/promoter_settlement_report.dart';
import 'package:provider/provider.dart';

class PromoterSettlementReportPage extends StatefulWidget {
  final int transactionId;

  const PromoterSettlementReportPage({
    super.key,
    required this.transactionId,
  });

  @override
  State<PromoterSettlementReportPage> createState() =>
      _PromoterSettlementReportPageState();
}

class _PromoterSettlementReportPageState
    extends State<PromoterSettlementReportPage> {
  final _batchController = TextEditingController();
  PromoterSettlementReport? _report;
  DateTimeRange? _dateRange;
  String? _error;
  int? _errorStatusCode;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool forceRefresh = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _errorStatusCode = null;
    });
    try {
      final report =
          await context.read<TransactionProvider>().fetchSettlementReport(
                transactionId: widget.transactionId,
                settlementBatchReference: _batchController.text.trim().isEmpty
                    ? null
                    : _batchController.text.trim(),
                fromDate: _dateRange?.start,
                toDate: _dateRange?.end,
                forceRefresh: forceRefresh,
              );
      if (!mounted) return;
      setState(() => _report = report);
    } on PromoterSettlementReportException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _errorStatusCode = error.statusCode;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) setState(() => _dateRange = picked);
  }

  void _clearFilters() {
    _batchController.clear();
    setState(() => _dateRange = null);
    _load(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Settlement Report · TXN${widget.transactionId}'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh report',
            onPressed: _loading ? null : () => _load(forceRefresh: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _filters(theme),
                const SizedBox(height: 12),
                if (_loading && _report == null)
                  const SizedBox(
                    height: 360,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  _errorCard(theme)
                else if (_report == null || _report!.isEmpty)
                  _emptyCard(theme)
                else
                  _reportBody(theme, _report!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters(ThemeData theme) => Card(
        elevation: 0,
        child: ExpansionTile(
          leading: Icon(Icons.filter_alt_outlined, color: theme.primaryColor),
          title: const Text('Report Filters'),
          subtitle: const Text('Optional batch reference and date range'),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Wrap(spacing: 10, runSpacing: 10, children: [
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _batchController,
                  decoration: const InputDecoration(
                    labelText: 'Settlement batch reference',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickDateRange,
                icon: const Icon(Icons.date_range),
                label: Text(_dateRange == null
                    ? 'Select date range'
                    : '${DateFormat('dd MMM yyyy').format(_dateRange!.start)} – ${DateFormat('dd MMM yyyy').format(_dateRange!.end)}'),
              ),
              FilledButton.icon(
                onPressed: _loading ? null : () => _load(forceRefresh: true),
                icon: const Icon(Icons.search),
                label: const Text('Apply'),
              ),
              TextButton(
                  onPressed: _loading ? null : _clearFilters,
                  child: const Text('Clear')),
            ]),
          ],
        ),
      );

  Widget _reportBody(ThemeData theme, PromoterSettlementReport report) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (report.metrics.isNotEmpty) _metricGrid(theme, report.metrics),
        ...report.promoterCards.map((section) => _section(theme, section)),
        ...report.sections.map((section) => _section(theme, section)),
        if (report.finalSummary.isNotEmpty)
          _finalSummary(theme, report.finalSummary),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
      ]);

  Widget _metricGrid(ThemeData theme, List<PromoterReportField> fields) =>
      LayoutBuilder(builder: (_, constraints) {
        final columns = constraints.maxWidth >= 800 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: fields
              .map((field) => SizedBox(
                    width: width,
                    child: _fieldCard(theme, field),
                  ))
              .toList(),
        );
      });

  Widget _fieldCard(ThemeData theme, PromoterReportField field) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withValues(alpha: .45)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(field.label,
              style:
                  theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
          const SizedBox(height: 6),
          Text(field.value,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _section(ThemeData theme, PromoterReportSection section) => Card(
        margin: const EdgeInsets.only(top: 12),
        elevation: 0,
        child: ExpansionTile(
          initiallyExpanded: true,
          leading: Icon(Icons.receipt_long_outlined, color: theme.primaryColor),
          title: Text(section.title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children:
              section.fields.map((field) => _fieldRow(theme, field)).toList(),
        ),
      );

  Widget _finalSummary(ThemeData theme, List<PromoterReportField> fields) =>
      Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            theme.primaryColor.withValues(alpha: .16),
            theme.cardColor,
          ]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.primaryColor.withValues(alpha: .4)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Final Settlement Summary',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const Divider(height: 24),
          ...fields.map((field) => _fieldRow(theme, field)),
        ]),
      );

  Widget _fieldRow(ThemeData theme, PromoterReportField field) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Expanded(child: Text(field.label)),
          const SizedBox(width: 16),
          Flexible(
              child: Text(field.value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );

  Widget _errorCard(ThemeData theme) => Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            Icon(Icons.error_outline, size: 42, color: theme.colorScheme.error),
            const SizedBox(height: 10),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _loading
                  ? null
                  : _errorStatusCode == 401
                      ? _returnToLogin
                      : () => _load(forceRefresh: true),
              icon: Icon(_errorStatusCode == 401 ? Icons.login : Icons.refresh),
              label: Text(_errorStatusCode == 401 ? 'Sign In' : 'Retry'),
            ),
          ]),
        ),
      );

  Future<void> _returnToLogin() async {
    await LocalSharePreferences.localSharePreferences.logOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  Widget _emptyCard(ThemeData theme) => Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(children: [
            Icon(Icons.description_outlined, size: 42, color: theme.hintColor),
            const SizedBox(height: 10),
            const Text('No settlement report data is available.'),
          ]),
        ),
      );

  @override
  void dispose() {
    _batchController.dispose();
    super.dispose();
  }
}
