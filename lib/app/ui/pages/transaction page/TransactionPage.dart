import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/widgets/CustomLineGraph.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:provider/provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/transactionProvider.dart';
import 'package:promoter_ott/data/models/response/userTransactionResponse.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:share_plus/share_plus.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  String selectedButton = 'W';
  String selectedGraphType = 'Revenue';

  List<Map<String, dynamic>> graphData = [];
  String selectedRange = 'W';
  bool isLoading = false;
  DateTimeRange? customRange;

  @override
  void initState() {
    super.initState();
    //_fetchGraphData();
    fetchGraphData(
      range: selectedRange,
    );
  }

  Future<void> fetchGraphData({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    setState(() => isLoading = true);
    List<Map<String, dynamic>> data = [];
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    await provider.fetchUserTransactions('');
    data = await GraphProvider.getTotalRevenueGraphWithLocation(
      startDate: startDate,
      endDate: endDate,
      isWeek: range == 'W',
      isMonth: range == 'M',
      isYear: range == 'Y',
    );
    setState(() {
      graphData = data;
      selectedRange = range;
      isLoading = false;
    });
  }

  Future<void> updateGraph(String label) async {
    setState(() => selectedButton = label);
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    await provider.fetchTransactionGraph(
      label == "W"
          ? 0
          : label == "M"
              ? 1
              : 2,
    );
  }

  void switchGraphType(String type) {
    setState(() => selectedGraphType = type);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;

    return Scaffold(
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ResponsiveWidget.isMobile(context)
                ? _buildMobileLayout(theme, provider)
                : _buildDesktopLayout(theme, provider),
          );
        },
      ),
    );
  }

  // MOBILE LAYOUT
  Widget _buildMobileLayout(ThemeData theme, TransactionProvider provider) {
    if (provider.isLoadingTransactions) {
      return const Center(child: CircularProgressIndicator());
    }

    final transactions = provider.filteredUserTransactionList;
    if (transactions.isEmpty) {
      return Center(
        child: Text('No transactions',
            style: TextStyle(color: theme.primaryColor)),
      );
    }

    return ListView.builder(
      itemCount: transactions.length,
      itemBuilder: (context, index) =>
          _buildTransactionCard(theme, transactions[index]),
    );
  }

  // DESKTOP LAYOUT
  Widget _buildDesktopLayout(ThemeData theme, TransactionProvider provider) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CHART
        Expanded(
          flex: 5,
          child: Card(
            color: theme.cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: provider.isLoadingChart
                  ? const Center(child: CircularProgressIndicator())
                  : CustomLineGraph(
                      title: 'Revenue Graph',
                      showTotal: true,
                      yAxisLabel: "",
                      graphData: graphData,
                      metrics: ['value'],
                      isWeek: selectedRange == 'W',
                      isMonth: selectedRange == 'M',
                      isYear: selectedRange == 'Y',
                      onRangeSelected: ({
                        required String range,
                        DateTime? startDate,
                        DateTime? endDate,
                      }) async {
                        await fetchGraphData(
                          range: range,
                          startDate: startDate,
                          endDate: endDate,
                        );
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // TRANSACTION LIST
        Expanded(
          flex: 3,
          child: Column(
            children: [
              CustomTextField(
                controller: provider.searchController,
                hintText: 'Search by user name',
                textInputType: TextInputType.text,
                prefixIcon: Icon(
                  Icons.search_sharp,
                  color: theme.canvasColor,
                ),
              ),
              const SizedBox(height: 10),
              provider.isLoadingTransactions
                  ? const Expanded(
                      child: Center(child: CircularProgressIndicator()))
                  : provider.filteredUserTransactionList.isEmpty
                      ? Expanded(
                          child: Center(
                            child: Text(
                              'No transactions',
                              style: TextStyle(color: theme.primaryColor),
                            ),
                          ),
                        )
                      : Expanded(
                          child: ListView.builder(
                            itemCount:
                                provider.filteredUserTransactionList.length,
                            itemBuilder: (context, index) {
                              return _buildTransactionCard(theme,
                                  provider.filteredUserTransactionList[index]);
                            },
                          ),
                        ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(
      ThemeData theme, UserTransactionData userTransactionData) {
    return Card(
      color: theme.cardColor,
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "TXN${userTransactionData.id}",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.share, color: theme.primaryColor),
                  onPressed: () {
                    Share.share(
                      'Transaction Details\n'
                      'Transaction ID: ${userTransactionData.id}\n'
                      'Date: ${userTransactionData.movie?.releaseDate ?? 'N/A'}\n'
                      'User Name: ${'${userTransactionData.user?.firstName} ${userTransactionData.user?.firstName} ' ?? 'N/A'}\n'
                      'User ID: ${userTransactionData.user?.id ?? 'N/A'}\n'
                      'Movie: ${userTransactionData.movie?.title ?? 'N/A'}\n'
                      'Price: ${userTransactionData.movie?.price ?? 'N/A'}\n'
                      'Accessible Till: ${userTransactionData.dateTo ?? 'N/A'}',
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Text(
            //     '${userTransactionData.user?.firstName} ${userTransactionData.user?.lastName}',
            //     style:
            //         const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            // const SizedBox(height: 4),
            // Text('User ID: ${userTransactionData.user?.id ?? ''}'),
            Row(
              children: [
                _buildInfoColumn(
                  'User: ${userTransactionData.user?.firstName} ${userTransactionData.user?.lastName}',
                  'User ID: ${userTransactionData.user?.id ?? ''}',
                ),
                _buildInfoColumn(
                  'Contact: ${userTransactionData.user?.mobileNumber ?? ''}',
                  'Reffered By: ${userTransactionData.refferedBy ?? ''}',
                ),
              ],
            ),
            const Divider(),

            // MOVIE INFO
            Row(
              children: [
                _buildInfoColumn(
                  'Movie',
                  userTransactionData.movie?.title ?? '',
                ),
                _buildInfoColumn(
                  'Price',
                  userTransactionData.movie?.price?.toString() ?? '',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildInfoColumn(
                  'Duration',
                  userTransactionData.movie?.runtime?.toString() ?? '',
                ),
                _buildInfoColumn(
                  'Date & Time',
                  userTransactionData.movie?.releaseDate ?? '',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            //style: _boldTextStyle(),
          ),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }

  TextStyle _boldTextStyle() => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
      );
}

class TransactionChartData {
  final String date;
  final double? revenue;

  TransactionChartData(this.date, this.revenue);
}
