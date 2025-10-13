import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/count_dashboard_provider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/widgets/CustomLineGraph.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class DashboardCardsWidget extends StatefulWidget {
  const DashboardCardsWidget({super.key});

  @override
  State<DashboardCardsWidget> createState() => _DashboardCardsWidgetState();
}

class _DashboardCardsWidgetState extends State<DashboardCardsWidget> {
  List<Map<String, dynamic>> graphData = [];
  String selectedRange = 'W';
  bool isLoading = false;
  String graphCount = '1'; // default to User Count

  Future<void> fetchGraphData({
    required String graphCount,
    required String range,
    required BuildContext context,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final locationProvider =
        Provider.of<LocationFilterProvider>(context, listen: false);
    setState(() => isLoading = true);
    List<Map<String, dynamic>> data = [];

    switch (graphCount) {
      case '1':
        data = await GraphProvider.getUserGraphDataWithLocation(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
        break;
      case '2':
        data = await GraphProvider.getTotalIncentiveGraphWithLocation(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
        break;
      case '3':
        data = await GraphProvider.getTotalTalukaPromotersGraphData(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
        break;
      case '4':
        data = await GraphProvider.getTotalDistrictPromotersGraphData(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
        break;
      case '5':
        data = await GraphProvider.getTotalStatePromotersGraphData(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
        break;
      default:
        data = [];
    }

    setState(() {
      graphData = data;
      selectedRange = range;
      this.graphCount = graphCount;
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchGraphData(
        graphCount: graphCount, range: selectedRange, context: context);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;
    var level =
        Provider.of<PromoterProvider>(context, listen: false).getCurrentLevel();

    return Consumer<CountDashboardProvider>(
      builder: (context, provider, _) {
        var cardData = _getCardData(level, provider);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _buildCards(context, theme, cardData),
          ),
        );
      },
    );
  }

  List<Map<String, String>> _getCardData(
      String level, CountDashboardProvider p) {
    final baseData = [
      {'title': 'Total Users', 'value': p.totalUser.toString(), 'graph': '1'},
      // {
      //   'title': 'Total Promoted Movies',
      //   'value': p.totalSale.toString(),
      //   'graph': '2'
      // },
      // {
      //   'title': 'Total User Incentive',
      //   'value': p.totalIncentive.toStringAsFixed(2),
      //   'graph': '3'
      // },
      // {
      //   'title': 'Total Movies Incentive',
      //   'value': p.totalRevenue.toStringAsFixed(2),
      //   'graph': '4'
      // },
      {
        'title': 'Total Incentive',
        'value': p.totalIncentive.toString(),
        'graph': '2'
      },
    ];

    final stateData = [
      {
        'title': 'Taluka Level Promoters',
        'value': p.totalTalukaPromoter.toString(),
        'graph': '3'
      },
      {
        'title': 'District Level Promoters',
        'value': p.totalDistrictPromoter.toString(),
        'graph': '4'
      },
    ];

    final nationalData = [
      ...stateData,
      {
        'title': 'State Level Promoters',
        'value': p.totalStatePromoter.toString(),
        'graph': '5'
      }
    ];

    if (level == "National") return [...baseData, ...nationalData];
    if (level == "State") return [...baseData, ...stateData];
    if (level == "District") {
      return [
        ...baseData,
        {
          'title': 'Taluka Level Promoters',
          'value': p.totalTalukaPromoter.toString(),
          'graph': '3'
        }
      ];
    }

    return baseData;
  }

  List<Widget> _buildCards(BuildContext context, ThemeData theme,
      List<Map<String, String>> cardData) {
    return cardData.map((data) {
      return Padding(
        padding: const EdgeInsets.all(4.0),
        child: SizedBox(
          height: 120,
          width: ResponsiveWidget.isMobile(context) ? 250 : 300,
          child: Card(
            color: theme.cardColor,
            child: InkWell(
              onTap: () async {
                String tappedGraphCount = data['graph']!;
                await fetchGraphData(
                  graphCount: tappedGraphCount,
                  range: selectedRange,
                  context: context,
                );

                showDialog(
                  context: context,
                  builder: (context) {
                    return StatefulBuilder(
                      builder: (context, setModalState) {
                        return Padding(
                          padding: EdgeInsets.all(
                              ResponsiveWidget.isMobile(context) ? 8 : 50),
                          child: Card(
                            color: theme.cardColor,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: _buildCustomLineGraph(
                                title: data['title']!,
                                graphCount: tappedGraphCount,
                                setModalState: setModalState,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    data['title']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: theme.canvasColor,
                      fontSize: ResponsiveWidget.isMobile(context) ? 16 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    data['value']!,
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontSize: ResponsiveWidget.isMobile(context) ? 25 : 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildCustomLineGraph({
    required String title,
    required String graphCount,
    required void Function(VoidCallback fn) setModalState,
  }) {
    return Stack(
      children: [
        CustomLineGraph(
          title: title,
          yAxisLabel: "",
          graphData: graphData,
          metrics: ['value'],
          isWeek: selectedRange == 'W',
          isMonth: selectedRange == 'M',
          isYear: selectedRange == 'Y',
          showTotal: true,
          onRangeSelected: ({
            required String range,
            DateTime? startDate,
            DateTime? endDate,
          }) async {
            await fetchGraphData(
              graphCount: graphCount,
              range: range,
              context: context,
              startDate: startDate,
              endDate: endDate,
            );
            setModalState(() {});
          },
        ),
        Positioned(
          right: 5,
          top: 5,
          child: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.remove),
          ),
        ),
      ],
    );
  }
}
