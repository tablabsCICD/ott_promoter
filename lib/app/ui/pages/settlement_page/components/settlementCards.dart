import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/SettlementDetailsPage.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class SettlementCard extends StatefulWidget {
  final List<SettlementRecord> settlementsData;

  const SettlementCard({super.key, required this.settlementsData});

  @override
  State<SettlementCard> createState() => _SettlementCardState();
}

class _SettlementCardState extends State<SettlementCard> {
  final TextEditingController searchController = TextEditingController();
  List<SettlementRecord> filteredSettlements = [];

  @override
  void initState() {
    super.initState();
    filteredSettlements = widget.settlementsData;
    searchController.addListener(_updateFilteredSettlements);
  }

  @override
  void didUpdateWidget(covariant SettlementCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settlementsData != widget.settlementsData) {
      setState(() {
        filteredSettlements = widget.settlementsData;
        _updateFilteredSettlements();
      });
    }
  }

  @override
  void dispose() {
    searchController.removeListener(_updateFilteredSettlements);
    searchController.dispose();
    super.dispose();
  }

  void _updateFilteredSettlements() {
    final searchText = searchController.text.toLowerCase();

    setState(() {
      if (searchText.isEmpty) {
        filteredSettlements = widget.settlementsData;
      } else {
        filteredSettlements = widget.settlementsData.where((settlement) {
          return (settlement.transactionId?.toLowerCase() ?? '')
                  .contains(searchText) ||
              settlement.startDate.toString().contains(searchText) ||
              settlement.endDate.toString().contains(searchText);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    if (widget.settlementsData.isEmpty) {
      return Center(
        child: Column(
          children: [
            SizedBox(
              height: 150,
            ),
            Text(
              "No settlement data available",
              style: TextStyle(color: theme.primaryColor),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildSearchBar(theme),
        const SizedBox(height: 5),
        filteredSettlements.isEmpty
            ? Center(
                child: Text(
                  "No matching results",
                  style: TextStyle(color: theme.primaryColor),
                ),
              )
            : _buildSettlementList(theme),
      ],
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: ResponsiveWidget.isMobile(context)
          ? SizedBox(
              width: 400,
              child: CustomTextField(
                controller: searchController,
                hintText: 'Search by dates, settlement ID ...',
                textInputType: TextInputType.text,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weekly Settlement',
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(
                  width: 400,
                  child: CustomTextField(
                    controller: searchController,
                    hintText: 'Search by dates, settlement ID ...',
                    textInputType: TextInputType.text,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSettlementList(ThemeData theme) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filteredSettlements.length,
        itemBuilder: (context, index) {
          return _buildSettlementCard(
              context, filteredSettlements[index], theme);
        },
      ),
    );
  }

  Widget _buildSettlementCard(
      BuildContext context, SettlementRecord data, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.0),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SettlementDetailsPage(settlement: data),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.canvasColor.withOpacity(0.2)),
          ),
          width: 320,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Settlement ID: ${data.transactionId ?? 'N/A'}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${DateFormat('yyyy-MM-dd').format(DateTime.fromMillisecondsSinceEpoch(data.startDate))} - "
                    "${DateFormat('yyyy-MM-dd').format(DateTime.fromMillisecondsSinceEpoch(data.endDate))}",
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 5.0),
                    child: Divider(),
                  ),
                  _buildDetailRow(
                    'Net Revenue',
                    data.commissionAmount.toString(),
                  ),
                  _buildDetailRow(
                    'TDS Amount',
                    data.tds.toString(),
                  ),
                  _buildDetailRow(
                    'Platform Charges',
                    data.settlementPlatformCharges.toString(),
                  ),
                  _buildDetailRow(
                    'Groass Revenue',
                    data.finalPayableAmount.toString(),
                  ),
                  const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDetailsDialog(
      BuildContext context, SettlementRecord data, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailTitle("Transaction ID", data.transactionId ?? 'N/A',
                  theme.primaryColor),
              const SizedBox(height: 8),
              Text(
                "From: ${DateFormat('yyyy-MM-dd').format(DateTime.fromMillisecondsSinceEpoch(data.startDate))}\n"
                "To: ${DateFormat('yyyy-MM-dd').format(DateTime.fromMillisecondsSinceEpoch(data.endDate))}",
              ),
              const SizedBox(height: 12),
              _buildSectionDivider(theme),
              _buildDetailRow(
                "Total Revenue", '0',
                //data.grossRevenue.toString(),
              ),
              _buildSectionDivider(theme),
              _buildDetailRow(
                "Total Incentive", '0',
                //data.grossRevenue.toString(),
              ),
              _buildSectionDivider(theme),
              _buildSection("Details", [
                _buildDetailRow(
                  "Total Users Onboarded", '0',
                  //data.grossRevenue.toString(),
                ),
                _buildDetailRow(
                  "Total User Incentive", '0',
                  //data.grossRevenue.toString(),
                ),
                _buildDetailRow(
                  "Total Movies Promoted", '0',
                  //data.grossRevenue.toString(),
                ),
                _buildDetailRow(
                  "Total Movie Incentive", '0',
                  //data.grossRevenue.toString(),
                ),
              ]),
              _buildSectionDivider(theme),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Add PDF generation logic here
            },
            child: Text("PDF", style: TextStyle(color: theme.primaryColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Close", style: TextStyle(color: theme.primaryColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTitle(String title, String value, Color color) {
    return Text(
      "$title: $value",
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
    );
  }

  Widget _buildSection(String heading, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 5),
        ...rows,
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildSectionDivider(ThemeData theme) {
    return Divider(color: theme.canvasColor.withOpacity(0.2));
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title)),
          const SizedBox(width: 8),
          Text(value, textAlign: TextAlign.right),
        ],
      ),
    );
  }
}
