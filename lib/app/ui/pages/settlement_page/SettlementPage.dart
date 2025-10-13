import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/settlement_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/components/settlementCards.dart';
import 'package:promoter_ott/app/ui/pages/help%20support%20page/HelpSupportPage.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SettlementPage extends StatefulWidget {
  const SettlementPage({super.key});

  @override
  State<SettlementPage> createState() => _SettlementPageState();
}

class _SettlementPageState extends State<SettlementPage> {
  final int _rowsPerPage = 10;
  int? _sortColumnIndex;
  bool _sortAscending = true;
  SettlementDataSource? _settlementDataSource;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = Provider.of<SettlementProvider>(context, listen: false);
      provider.fetchSettlementRecords().then((_) {
        setState(() {
          _settlementDataSource = SettlementDataSource(provider.records);
        });
      });
    });
  }

  void _sort<T>(
    Comparable<T> Function(SettlementRecord d) getField,
    int columnIndex,
    bool ascending,
  ) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
      _settlementDataSource?.sort(getField, ascending);
    });
  }

  @override
  Widget build(BuildContext context) {
    final settlementProvider = Provider.of<SettlementProvider>(context);
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SettlementCard(settlementsData: settlementProvider.records),
            const SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  child: DataTableTheme(
                    data: DataTableThemeData(
                      headingRowColor: WidgetStateProperty.all(theme.cardColor),
                      dataRowColor: WidgetStateProperty.all(theme.cardColor),
                    ),
                    child: _settlementDataSource == null
                        ? Shimmer.fromColors(
                            baseColor: theme.cardColor,
                            highlightColor:
                                theme.scaffoldBackgroundColor.withOpacity(0.5),
                            child: Column(
                              children: [
                                Container(
                                  height: 900,
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(
                                      15,
                                    ),
                                    border: Border.all(
                                      color: theme.cardColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : settlementProvider.records.isEmpty
                            ? SizedBox()
                            : PaginatedDataTable(
                                header: Text(
                                  'Settlement Records',
                                  style: TextStyle(
                                    color: theme.primaryColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                columns: _buildColumns(theme),
                                source: _settlementDataSource!,
                                rowsPerPage: _rowsPerPage,
                                sortColumnIndex: _sortColumnIndex,
                                sortAscending: _sortAscending,
                                showCheckboxColumn: false,
                              ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.primaryColor,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HelpSupportPage()),
        ),
        child: const Icon(Icons.message_rounded),
      ),
    );
  }

  List<DataColumn> _buildColumns(ThemeData theme) {
    return [
      _buildSortableColumn(
          'Transaction ID', (d) => d.transactionId ?? '', 0, theme),
      _buildSortableColumn('Start Date', (d) => d.startDate, 1, theme),
      _buildSortableColumn('End Date', (d) => d.endDate, 2, theme),
      _buildSortableColumn('Gross Revenue', (d) => d.grossRevenue, 3, theme,
          numeric: true),
      _buildSortableColumn('Tax Deduction', (d) => d.taxDeduction, 4, theme,
          numeric: true),
      _buildSortableColumn('Net Revenue', (d) => d.netRevenue, 5, theme,
          numeric: true),
      _buildSortableColumn(
          'OTT Share', (d) => d.ottPlatformRevenueShare, 6, theme,
          numeric: true),
      _buildSortableColumn(
          'Media House Share', (d) => d.mediaHouseRevenueShare, 7, theme,
          numeric: true),
      _buildSortableColumn('Total Purchases', (d) => d.totalPurchases, 8, theme,
          numeric: true),
      _buildSortableColumn(
          'Most Purchased Movie', (d) => d.mostPurchasedMovie, 9, theme),
    ];
  }

  DataColumn _buildSortableColumn(
    String title,
    Comparable Function(SettlementRecord) getField,
    int index,
    ThemeData theme, {
    bool numeric = false,
  }) {
    return DataColumn(
      label: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: theme.primaryColor,
        ),
      ),
      numeric: numeric,
      onSort: (columnIndex, ascending) =>
          _sort(getField, columnIndex, ascending),
    );
  }
}

class SettlementDataSource extends DataTableSource {
  final List<SettlementRecord> _records;
  final List<SettlementRecord> _sortedRecords;

  SettlementDataSource(this._records) : _sortedRecords = List.from(_records);

  void sort<T>(
      Comparable<T> Function(SettlementRecord) getField, bool ascending) {
    _sortedRecords.sort((a, b) {
      final aVal = getField(a);
      final bVal = getField(b);
      return ascending
          ? Comparable.compare(aVal, bVal)
          : Comparable.compare(bVal, aVal);
    });
    notifyListeners();
  }

  @override
  DataRow getRow(int index) {
    final r = _sortedRecords[index];
    final formatter = NumberFormat.currency(symbol: '₹');
    final dateFormat = DateFormat('yyyy-MM-dd');

    return DataRow(cells: [
      DataCell(Text(r.transactionId ?? 'N/A')),
      DataCell(Text(
          dateFormat.format(DateTime.fromMillisecondsSinceEpoch(r.startDate)))),
      DataCell(Text(
          dateFormat.format(DateTime.fromMillisecondsSinceEpoch(r.endDate)))),
      DataCell(Text(formatter.format(r.grossRevenue))),
      DataCell(Text(formatter.format(r.taxDeduction))),
      DataCell(Text(formatter.format(r.netRevenue))),
      DataCell(Text(formatter.format(r.ottPlatformRevenueShare))),
      DataCell(Text(formatter.format(r.mediaHouseRevenueShare))),
      DataCell(Text('${r.totalPurchases}')),
      DataCell(Text(r.mostPurchasedMovie)),
    ]);
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _sortedRecords.length;

  @override
  int get selectedRowCount => 0;
}
