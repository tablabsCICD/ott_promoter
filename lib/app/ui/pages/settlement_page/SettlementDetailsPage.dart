import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:provider/provider.dart';

class SettlementDetailsPage extends StatefulWidget {
  final SettlementRecord settlement;

  const SettlementDetailsPage({
    super.key,
    required this.settlement,
  });

  @override
  State<SettlementDetailsPage> createState() => _SettlementDetailsPageState();
}

class _SettlementDetailsPageState extends State<SettlementDetailsPage> {
  static const int _transactionPageSize = 10;
  int _transactionPage = 0;

  SettlementRecord get settlement => widget.settlement;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settlement Details'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildOverview(theme),
                const SizedBox(height: 12),
                _section(
                  theme,
                  title: 'Customer Payment Details',
                  icon: Icons.receipt_long_outlined,
                  initiallyExpanded: true,
                  children: [
                    _amountRow(
                        theme, 'Customer Payment', settlement.customerPayment),
                    _amountRow(theme, 'Base Amount', settlement.baseAmount),
                    _amountRow(theme, 'GST Amount', settlement.gstAmount,
                        negative: true),
                    _amountRow(
                        theme, 'Gateway Charges', settlement.gatewayCharges,
                        negative: true),
                    const Divider(),
                    _amountRow(theme, 'Net Revenue', settlement.netRevenue,
                        strong: true),
                  ],
                ),
                _section(
                  theme,
                  title: 'Promoter Commission Details',
                  icon: Icons.percent_rounded,
                  children: [
                    _textRow(
                      theme,
                      'Promoter Level',
                      _displayPromoterLevel(settlement.promoterLevel),
                    ),
                    _textRow(
                      theme,
                      'Commission Percentage',
                      _percentage(settlement.promoterCommissionPercentage),
                    ),
                    const Divider(),
                    _amountRow(
                        theme,
                        'Promoter Gross Amount',
                        settlement.promoterGrossAmount,
                        strong: true),
                  ],
                ),
                _section(
                  theme,
                  title: 'Settlement Deductions',
                  icon: Icons.remove_circle_outline_rounded,
                  children: [
                    _amountRow(theme, 'TDS', settlement.tdsAmount,
                        negative: true),
                    _amountRow(
                        theme, 'Amount After TDS', settlement.amountAfterTds),
                    _amountRow(
                      theme,
                      'Payout Charge',
                      settlement.payoutCharge,
                      negative: true,
                    ),
                    _amountRow(
                        theme, 'Other Deductions', settlement.otherDeductions,
                        negative: true),
                    const Divider(),
                    _amountRow(
                      theme,
                      'Total Deductions',
                      settlement.totalDeductions,
                      negative: true,
                      strong: true,
                    ),
                  ],
                ),
                _buildFinalSummary(theme),
                if (settlement.transactions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildTransactions(theme),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverview(ThemeData theme) {
    return Card(
      elevation: 0,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 24,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            _overviewItem(
                theme, 'Settlement ID', settlement.transactionId ?? 'N/A'),
            _overviewItem(theme, 'Promoter ID',
                settlement.promoterId?.toString() ?? 'N/A'),
            _overviewItem(
              theme,
              'Promoter Level',
              _displayPromoterLevel(settlement.promoterLevel),
            ),
            _overviewItem(theme, 'Period', settlement.settlementPeriod),
            _overviewItem(
                theme, 'Period Start', _periodDate(settlement.startDate)),
            _overviewItem(
                theme, 'Period End', _periodDate(settlement.endDate)),
            _overviewItem(
                theme, 'Settlement Date', _date(settlement.settlementDate)),
            _overviewItem(theme, 'Status', settlement.status,
                color: _statusColor(settlement.status)),
            _overviewItem(
                theme, 'Total Transactions', '${settlement.totalTransactions}'),
            _overviewItem(
                theme, 'Total Purchases', '${settlement.totalPurchases}'),
          ],
        ),
      ),
    );
  }

  Widget _overviewItem(ThemeData theme, String label, String value,
      {Color? color}) {
    return SizedBox(
      width: 210,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: theme.canvasColor.withValues(alpha: 0.65),
                  fontSize: 12)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color ?? theme.canvasColor,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _section(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required List<Widget> children,
    bool initiallyExpanded = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      elevation: 0,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: Icon(icon, color: theme.primaryColor),
        title: Text(title,
            style: TextStyle(
                color: theme.canvasColor, fontWeight: FontWeight.w700)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: children,
      ),
    );
  }

  Widget _buildFinalSummary(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          theme.primaryColor.withValues(alpha: 0.16),
          theme.cardColor,
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.account_balance_wallet_outlined,
                color: theme.primaryColor),
            const SizedBox(width: 10),
            Text('Final Settlement Summary',
                style: TextStyle(
                    color: theme.canvasColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 14),
          _amountRow(theme, 'Total Net Revenue', settlement.netRevenue),
          _amountRow(
              theme, 'Promoter Gross Amount', settlement.promoterGrossAmount),
          _amountRow(theme, 'Total Deductions', settlement.totalDeductions,
              negative: true),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Text('Final Payable Amount',
                    style: TextStyle(
                        color: theme.canvasColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
              ),
              Text(
                _currency(settlement.finalPayableAmount),
                style: TextStyle(
                    color: theme.primaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactions(ThemeData theme) {
    final transactions = settlement.transactions;
    final pages = (transactions.length / _transactionPageSize).ceil();
    final start = _transactionPage * _transactionPageSize;
    final end = (start + _transactionPageSize).clamp(0, transactions.length);
    final visible = transactions.sublist(start, end);

    return Card(
      elevation: 0,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transaction Breakdown',
                style: TextStyle(
                    color: theme.canvasColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Transaction ID')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Content')),
                  DataColumn(label: Text('Purchase Date')),
                  DataColumn(label: Text('Customer Payment')),
                  DataColumn(label: Text('GST')),
                  DataColumn(label: Text('Platform Charges')),
                  DataColumn(label: Text('Net Revenue')),
                  DataColumn(label: Text('Commission Earned')),
                ],
                rows: visible
                    .map((item) => DataRow(cells: [
                          DataCell(Text(item.transactionId)),
                          DataCell(Text(item.customerName)),
                          DataCell(Text(item.contentTitle)),
                          DataCell(Text(_date(item.purchaseDate))),
                          DataCell(Text(_currency(item.customerPayment))),
                          DataCell(Text(_currency(item.gst))),
                          DataCell(Text(_currency(item.platformCharges))),
                          DataCell(Text(_currency(item.netRevenue))),
                          DataCell(Text(_currency(item.commissionEarned))),
                        ]))
                    .toList(),
              ),
            ),
            if (pages > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: _transactionPage == 0
                        ? null
                        : () => setState(() => _transactionPage--),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${_transactionPage + 1} / $pages'),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: _transactionPage + 1 >= pages
                        ? null
                        : () => setState(() => _transactionPage++),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _amountRow(ThemeData theme, String label, num amount,
      {bool negative = false, bool strong = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: theme.canvasColor,
                      fontWeight: strong ? FontWeight.w700 : FontWeight.w400))),
          Text('${negative && amount != 0 ? '- ' : ''}${_currency(amount)}',
              style: TextStyle(
                  color: theme.canvasColor,
                  fontWeight: strong ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _textRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Expanded(
            child: Text(label, style: TextStyle(color: theme.canvasColor))),
        Text(value,
            style: TextStyle(
                color: theme.canvasColor, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _emptyLine(ThemeData theme, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(text,
            style: TextStyle(color: theme.canvasColor.withValues(alpha: 0.65))),
      );

  String _currency(num value) =>
      NumberFormat.currency(
        locale: 'en_IN',
        symbol: '\u20b9',
        decimalDigits: 4,
      ).format(value);

  String _percentage(num value) => '${NumberFormat('0.####').format(value)}%';

  String _date(int millis) {
    if (millis <= 0) return 'N/A';
    return DateFormat('dd MMM yyyy, hh:mm a')
        .format(DateTime.fromMillisecondsSinceEpoch(millis).toLocal());
  }

  String _periodDate(int millis) =>
      millis <= 0 ? 'Not available' : _date(millis);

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

  String _displayPromoterLevel(String level) {
    final upper = level.trim().toUpperCase();
    if (upper == 'INFLUENCER_PROMOTER' ||
        upper == 'PROMOTER_INFLUENCER' ||
        upper == 'INFLUENCER') {
      return 'Influencer Promoter';
    }
    return level.isEmpty ? 'N/A' : level;
  }
}
