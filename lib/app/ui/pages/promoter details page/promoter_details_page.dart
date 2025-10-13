import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/components/buildList.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/components/stat_tile.dart';
import 'package:promoter_ott/app/widgets/CustomLineGraph.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:provider/provider.dart';

// class ChartData {
//   final String date;
//   final double revenue;
//   final int usersOnboarded;

//   ChartData(this.date, this.revenue, this.usersOnboarded);
// }

class PromoterDetailsPage extends StatefulWidget {
  final PromoterObject promoter;

  const PromoterDetailsPage({super.key, required this.promoter});

  @override
  State<PromoterDetailsPage> createState() => _PromoterDetailsPageState();
}

class _PromoterDetailsPageState extends State<PromoterDetailsPage> {
  List<Map<String, dynamic>> graphData = [];
  String selectedRange = 'W';
  bool isLoading = false;
  DateTimeRange? customRange;

  //final userIdhh = widget.promoter.userId?.id;
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      updateData();
      fetchGraphData(range: 'W'); // Default graph data on page load
    });
  }

  void updateData() {
    final code = widget.promoter.userId?.refferCode;
    Provider.of<PromoterProvider>(context, listen: false)
        .getPromotersByUserReferalCode(code ?? '');
    Provider.of<PromoterProvider>(context, listen: false)
        .getUsersByUserReferalCode(code ?? '');
  }

  Future<void> fetchGraphData({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final userIdhh = widget.promoter.userId?.id;

    setState(() => isLoading = true);
    List<Map<String, dynamic>> data = [];

    data = await GraphProvider.getTotalPromotersRevenueByUserId(
      userId: userIdhh.toString(),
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

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;
    final user = widget.promoter.userId;
    final promoterProvider = Provider.of<PromoterProvider>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () async {
              setState(() => isLoading = true);

              await fetchGraphData(range: selectedRange);

              setState(() => isLoading = false);

              if (!mounted) return;

              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return Dialog(
                    backgroundColor: theme.cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: StatefulBuilder(
                        builder: (context, setStateDialog) {
                          return CustomLineGraph(
                            title: 'Revenue',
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
                              setState(() => isLoading = true);

                              await fetchGraphData(
                                range: range,
                                startDate: startDate,
                                endDate: endDate,
                              );

                              setState(() => isLoading = false);
                              setStateDialog(() {}); // Rebuild the dialog
                            },
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
            icon: Icon(Icons.analytics_outlined, color: theme.primaryColor),
            label:
                Text('Analysis', style: TextStyle(color: theme.primaryColor)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Text(
                'Joining Date: ${widget.promoter.createdDate?.toString().split(" ").first ?? "-"}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            CircleAvatar(
              radius: 50,
              backgroundColor: theme.cardColor,
              foregroundImage: NetworkImage(user?.profilePhoto ?? ''),
              child: Icon(
                Icons.person,
                color: theme.scaffoldBackgroundColor,
                size: 50,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '${user?.firstName ?? ""} ${user?.lastName ?? ""}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              '${widget.promoter.level} Level Promoter',
              style: const TextStyle(fontSize: 20, color: Colors.grey),
            ),
            Text(
              '${user?.mobileNumber} | ${user?.emailId}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            widget.promoter.level == 'National'
                ? Text(
                    widget.promoter.location?.country ?? '',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  )
                : widget.promoter.level == 'State'
                    ? Text(
                        '${widget.promoter.location?.state ?? ''}, '
                        '${widget.promoter.location?.country ?? ''}',
                        style:
                            const TextStyle(fontSize: 16, color: Colors.grey),
                        textAlign: TextAlign.center,
                      )
                    : widget.promoter.level == 'District'
                        ? Text(
                            '${widget.promoter.location?.district ?? ''}, '
                            '${widget.promoter.location?.state ?? ''}, '
                            '${widget.promoter.location?.country ?? ''}',
                            style: const TextStyle(
                                fontSize: 16, color: Colors.grey),
                            textAlign: TextAlign.center,
                          )
                        : Text(
                            '${widget.promoter.location?.taluka ?? ''}, '
                            '${widget.promoter.location?.district ?? ''}, '
                            '${widget.promoter.location?.state ?? ''}, '
                            '${widget.promoter.location?.country ?? ''}',
                            style: const TextStyle(
                                fontSize: 16, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                StatTile(label: 'Refer', value: promoterProvider.refer ?? ''),
                StatTile(
                    label: 'Incentive',
                    value: promoterProvider.incentive ?? ''),
                StatTile(
                    label: 'Revenue', value: promoterProvider.revenue ?? ''),
              ],
            ),
            const Divider(height: 32, thickness: 1),
            SizedBox(
              height: 800,
              width: double.infinity,
              child: BuildList(widget.promoter),
            ),
            const SizedBox(height: 800),
          ],
        ),
      ),
    );
  }
}

// class GraphPage extends StatefulWidget {
//   @override
//   _GraphPageState createState() => _GraphPageState();
// }

// class _GraphPageState extends State<GraphPage> {
//   String selectedButton = 'W';
//   String selectedGraphType = 'Revenue';

//   List<ChartData> chartData = [
//     ChartData("20-May", 1000, 5),
//     ChartData("21-May", 1200, 8),
//     ChartData("22-May", 800, 3),
//     ChartData("23-May", 1500, 10),
//     ChartData("24-May", 900, 4),
//     ChartData("25-May", 2000, 12),
//     ChartData("26-May", 1700, 7),
//   ];

//   late List<ChartData> filteredData;

//   @override
//   void initState() {
//     super.initState();
//     filteredData = getFilteredData(7);
//   }

//   List<ChartData> getFilteredData(int days) {
//     if (chartData.isEmpty) return [];
//     return days >= chartData.length
//         ? chartData
//         : chartData.sublist(chartData.length - days);
//   }

//   void updateGraph(String label, int days) {
//     setState(() {
//       selectedButton = label;
//       filteredData = getFilteredData(days);
//     });
//   }

//   void switchGraphType(String type) {
//     setState(() {
//       selectedGraphType = type;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Analysis"),
//         backgroundColor: Colors.black,
//         actions: [
//           DropdownButton<String>(
//             value: selectedGraphType,
//             dropdownColor: Colors.black,
//             icon: const Icon(
//               Icons.arrow_drop_down,
//               color: Colors.white,
//             ),
//             underline: const SizedBox(),
//             items: ['Revenue', 'Users Onboarded'].map((type) {
//               return DropdownMenuItem(
//                 value: type,
//                 child: Text(
//                   type,
//                   style: const TextStyle(color: Colors.white),
//                 ),
//               );
//             }).toList(),
//             onChanged: (value) => switchGraphType(value!),
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Expanded(
//               child: SfCartesianChart(
//                 title: ChartTitle(
//                   text: selectedGraphType == 'Revenue'
//                       ? 'Revenue Analysis'
//                       : 'User Onboarding Analysis',
//                 ),
//                 tooltipBehavior: TooltipBehavior(enable: true),
//                 primaryXAxis: CategoryAxis(),
//                 series: <CartesianSeries>[
//                   LineSeries<ChartData, String>(
//                     dataSource: filteredData,
//                     xValueMapper: (ChartData data, _) => data.date,
//                     yValueMapper: (ChartData data, _) =>
//                         selectedGraphType == 'Revenue'
//                             ? data.revenue
//                             : data.usersOnboarded.toDouble(),
//                     color: theme.primaryColor,
//                     markerSettings: const MarkerSettings(isVisible: true),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildRangeButton('W', 7, theme),
//                 _buildRangeButton('M', 30, theme),
//                 _buildRangeButton('Y', 365, theme),
//                 _buildRangeButton('All', chartData.length, theme),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRangeButton(String label, int days, ThemeData theme) {
//     final isSelected = selectedButton == label;
//     return InkWell(
//       onTap: () => updateGraph(label, days),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: isSelected ? const Color(0xFFE50914) : theme.cardColor,
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             color: isSelected ? Colors.white : theme.canvasColor,
//           ),
//         ),
//       ),
//     );
//   }
// }
