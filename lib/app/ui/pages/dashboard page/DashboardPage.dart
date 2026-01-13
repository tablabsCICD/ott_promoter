import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/provider/count_dashboard_provider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/app/provider/settlement_provider.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/components/add_promoter_dialog.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/components/add_promoter_with_user_dialog.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/components/AddUserPage.dart';
import 'package:promoter_ott/app/widgets/LocationFilterWidget.dart';
import 'package:promoter_ott/data/models/request/save_promoter_request.dart';
import 'package:promoter_ott/data/models/request/save_promoter_with_user_request.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/ui/pages/dashboard%20page/component/dashboard_card_widget.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/components/settlementCards.dart';
import 'package:promoter_ott/app/widgets/CustomLineGraph.dart';
import '../../../provider/themeProvider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Map<String, dynamic>> graphData = [];
  String selectedRange = 'W';
  bool isLoading = false;
  DateTimeRange? customRange;

  @override
  void initState() {
    super.initState();
    fetchGraphData(range: selectedRange);
    final locationProvider =
        Provider.of<LocationFilterProvider>(context, listen: false);
    Future.microtask(() async {
      await locationProvider.loadFilters();

      // Set local variables after loading from SharedPreferences
      setState(() {
        selectedCountry = locationProvider.country;
        selectedState = locationProvider.state;
        selectedDistrict = locationProvider.district;
        selectedTaluka = locationProvider.taluka;
      });
    });

    _loadDashboardData(locationProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).setValue();
    });

    Future.microtask(() =>
        Provider.of<SettlementProvider>(context, listen: false)
            .fetchSettlementRecords());
  }

  void _loadDashboardData(LocationFilterProvider provider) {
    Provider.of<CountDashboardProvider>(context, listen: false)
        .getDashboardData(locationFilterProvider: provider);
    _buildCustomLineGraph(title: 'Revenue data');
    //Provider.of<SettlementProvider>(context).fetchSettlementRecords();
  }

  //location filter
  String? selectedCountry;
  String? selectedState;
  String? selectedDistrict;
  String? selectedTaluka;

  // void _openFilterDialog() async {
  //   final result = await showGeneralDialog<Map<String, String?>>(
  //     context: context,
  //     barrierDismissible: true,
  //     barrierLabel: "Filter",
  //     pageBuilder: (context, animation, secondaryAnimation) {
  //       return const LocationFilterWidget();
  //     },
  //     transitionBuilder: (context, animation, secondaryAnimation, child) {
  //       return FadeTransition(
  //         opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
  //         child: child,
  //       );
  //     },
  //   );

  //   if (result != null) {
  //     setState(() {
  //       selectedCountry = result['country'];
  //       selectedState = result['state'];
  //       selectedDistrict = result['district'];
  //       selectedTaluka = result['taluka'];
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    var settlementProvider = Provider.of<SettlementProvider>(context);
    List<SettlementRecord> settlementsList = settlementProvider.records;

    var selectedThemeData = Provider.of<ThemeProvider>(context).getTheme;
    final selectedPromoterLevel =
        Provider.of<PromoterProvider>(context).getCurrentLevel();
    final userProvider = Provider.of<UserProvider>(context);
    final promoterProvider =
        Provider.of<PromoterProvider>(context, listen: false);
    return Scaffold(
        backgroundColor: selectedThemeData.scaffoldBackgroundColor,
        body: SingleChildScrollView(
          child: Padding(
            padding:
                const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ResponsiveWidget.isDesktop(context)
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage: AssetImage(ImageConstant.profile),
                            backgroundColor:
                                selectedThemeData.scaffoldBackgroundColor,
                            foregroundImage: NetworkImage(
                              userProvider.userObj.profilePhoto ?? '',
                            ),
                          ),
                          const SizedBox(width: 20),

                          // User Info
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          "${userProvider.userObj.firstName} ${userProvider.userObj.lastName} ",
                                      style: TextStyle(
                                        color: selectedThemeData.primaryColor,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          '- ${promoterProvider.currentLevel.toString().split('.').last} Promoter',
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${userProvider.userObj.mobileNumber} | ${userProvider.userObj.emailId}',
                              ),
                            ],
                          ),

                          const Spacer(),
                          const LocationFilterWidget(),

                          // // Location Filters (conditionally shown)
                          // if (selectedCountry != null) ...[
                          //   Text("Country: $selectedCountry"),
                          //   const SizedBox(width: 8),
                          // ],
                          // if (selectedState != null) ...[
                          //   Text("State: $selectedState"),
                          //   const SizedBox(width: 8),
                          // ],
                          // if (selectedDistrict != null) ...[
                          //   Text("District: $selectedDistrict"),
                          //   const SizedBox(width: 8),
                          // ],
                          // if (selectedTaluka != null) ...[
                          //   Text("Taluka: $selectedTaluka"),
                          //   const SizedBox(width: 8),
                          // ],

                          // // Clear icon only if any filter is applied
                          // if (selectedCountry != null ||
                          //     selectedState != null ||
                          //     selectedDistrict != null ||
                          //     selectedTaluka != null)
                          //   IconButton(
                          //     onPressed: _clearFilter,
                          //     icon: Icon(
                          //       Icons.clear_sharp,
                          //       color: selectedThemeData.primaryColor,
                          //     ),
                          //   ),

                          // // Select filter button
                          // GestureDetector(
                          //   onTap: _openFilterDialog,
                          //   child: Container(
                          //     margin: const EdgeInsets.all(8),
                          //     padding: const EdgeInsets.symmetric(
                          //         vertical: 6, horizontal: 12),
                          //     decoration: BoxDecoration(
                          //       color: selectedThemeData.primaryColor,
                          //       borderRadius: BorderRadius.circular(15),
                          //     ),
                          //     child: const Center(
                          //       child: Text(
                          //         'Select Location',
                          //         style: TextStyle(color: Colors.white),
                          //       ),
                          //     ),
                          //   ),
                          // ),
                        ],
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                  radius: 20,
                                  backgroundImage:
                                      AssetImage(ImageConstant.logo2),
                                  backgroundColor:
                                      selectedThemeData.scaffoldBackgroundColor,
                                  foregroundImage: NetworkImage(
                                    userProvider.userObj.profilePhoto ?? '',
                                  )),
                              const SizedBox(width: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text:
                                              "${userProvider.userObj.firstName} ${userProvider.userObj.lastName} ",
                                          style: TextStyle(
                                            color:
                                                selectedThemeData.primaryColor,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              '- ${promoterProvider.currentLevel.toString().split('.').last} Promoter',
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${userProvider.userObj.mobileNumber} | ${userProvider.userObj.emailId}',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                DashboardCardsWidget(),
                Divider(color: selectedThemeData.canvasColor.withOpacity(0.4)),
                const SizedBox(height: 6),

                // Revenue Graph
                SizedBox(
                  height: 450,
                  child: Card(
                    color: selectedThemeData.cardColor,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: _buildCustomLineGraph(
                        title: 'Revenue Data',
                        // setModalState: setModalState,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                SettlementCard(settlementsData: settlementsList),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
        floatingActionButton: SpeedDial(
          tooltip: 'options',
          icon: Icons.menu,
          activeIcon: Icons.close,
          backgroundColor: selectedThemeData.primaryColor,
          foregroundColor: Colors.white,
          overlayColor: Colors.black,
          overlayOpacity: 0.5,
          spacing: 12,
          spaceBetweenChildren: 10,
          children: selectedPromoterLevel == "Taluka"
              ? [
                  SpeedDialChild(
                    child: Icon(
                      Icons.people_alt_rounded,
                      color: Colors.white,
                    ),
                    label: 'Add User',
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    labelBackgroundColor: selectedThemeData.primaryColor,
                    backgroundColor: selectedThemeData.primaryColor,
                    onTap: () => showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AddUserPage();
                      },
                    ),
                  ),
                  SpeedDialChild(
                      child: Icon(
                        Icons.refresh_sharp,
                        color: Colors.white,
                      ),
                      label: 'Refresh',
                      labelStyle: TextStyle(
                        color: Colors.white,
                      ),
                      labelBackgroundColor: selectedThemeData.primaryColor,
                      backgroundColor: selectedThemeData.primaryColor,
                      onTap: () {}),
                ]
              : [
                  SpeedDialChild(
                    child: Icon(
                      Icons.people_alt_rounded,
                      color: Colors.white,
                    ),
                    label: 'Add User',
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    labelBackgroundColor: selectedThemeData.primaryColor,
                    backgroundColor: selectedThemeData.primaryColor,
                    onTap: () => showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AddUserPage();
                      },
                    ),
                  ),
                  SpeedDialChild(
                    child: Icon(
                      Icons.supervisor_account,
                      color: Colors.white,
                    ),
                    label: 'Add Promoter',
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    labelBackgroundColor: selectedThemeData.primaryColor,
                    backgroundColor: selectedThemeData.primaryColor,
                    onTap: () => _openAddPromoterForm(),
                  ),
                  SpeedDialChild(
                    child: Icon(
                      Icons.supervisor_account,
                      color: Colors.white,
                    ),
                    label: 'Add Promoter With User',
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    labelBackgroundColor: selectedThemeData.primaryColor,
                    backgroundColor: selectedThemeData.primaryColor,
                    onTap: () => _openAddPromoterWithUserForm(),
                  ),
                  SpeedDialChild(
                    child: Icon(
                      Icons.refresh_sharp,
                      color: Colors.white,
                    ),
                    label: 'Refresh',
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    labelBackgroundColor: selectedThemeData.primaryColor,
                    backgroundColor: selectedThemeData.primaryColor,
                    onTap: _refreshDashboard,
                  ),
                ],
        )
        // IconButton(
        //   tooltip:
        //       selectedPromoterLevel == "Taluka" ? 'Add User' : 'Add Promoter',
        //   style: IconButton.styleFrom(
        //     backgroundColor: selectedThemeData.primaryColor,
        //   ),
        //   onPressed: () {
        //     if (selectedPromoterLevel == "Taluka") {
        // showDialog(
        //   context: context,
        //   builder: (BuildContext context) {
        //     return AddUserPage();
        //   },
        // );
        //     } else {
        //       _openAddPromoterForm();
        //     }
        //   },
        //   icon: const Padding(
        //     padding: EdgeInsets.all(3.0),
        //     child: Icon(Icons.add, color: Colors.white, size: 29),
        //   ),
        // ),
        );
  }

  void showAddPromoterDialog(
      BuildContext context, void Function(SavePromoterRequest) onAdd) {
    final currentLevel =
        Provider.of<PromoterProvider>(context, listen: false).getCurrentLevel();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AddPromoterDialog(
          onAdd: onAdd,
          selectedPromoterLevel: currentLevel,
        );
      },
    );
  }

  void _openAddPromoterForm() {
    showAddPromoterDialog(context, _onAddPromoter);
  }

  void _openAddPromoterWithUserForm() {
    showAddPromoterWithUserDialog(context, _onAddPromoterWithUser);
  }

  void _onAddPromoter(SavePromoterRequest promoter) {
    final provider = Provider.of<PromoterProvider>(context, listen: false);
    provider.createPromoters(promoter);
  }

  void _onAddPromoterWithUser(SavePromoterWithUserRequest promoter) {
    final provider = Provider.of<PromoterProvider>(context, listen: false);
    provider.createPromotersWithUser(promoter);
  }

  Widget _buildCustomLineGraph({
    required String title,
    // required void Function(VoidCallback fn) setModalState,
  }) {
    return CustomLineGraph(
      showTotal: true,
      title: title,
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
        // setModalState(() {});
      },
    );
  }

  Future<void> fetchGraphData({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final locationProvider =
        Provider.of<LocationFilterProvider>(context, listen: false);
    setState(() => isLoading = true);
    List<Map<String, dynamic>> data = [];

    data = await GraphProvider.getTotalRevenueGraphWithLocation(
        startDate: startDate,
        endDate: endDate,
        isWeek: range == 'W',
        isMonth: range == 'M',
        isYear: range == 'Y',
        locationFilterProvider: locationProvider);
    setState(() {
      graphData = data;
      selectedRange = range;
      isLoading = false;
    });
  }

  //refresh page
  Future<void> _refreshDashboard() async {
    setState(() => isLoading = true);

    final locationProvider =
        Provider.of<LocationFilterProvider>(context, listen: false);

    // Reload filters and location values
    await locationProvider.loadFilters();

    // Update selected filters
    setState(() {
      selectedCountry = locationProvider.country;
      selectedState = locationProvider.state;
      selectedDistrict = locationProvider.district;
      selectedTaluka = locationProvider.taluka;
    });

    // Refresh dashboard counts
    await Provider.of<CountDashboardProvider>(context, listen: false)
        .getDashboardData(locationFilterProvider: locationProvider);

    // Refresh settlements
    await Provider.of<SettlementProvider>(context, listen: false)
        .fetchSettlementRecords();

    // Refresh graph
    await fetchGraphData(range: selectedRange);

    setState(() => isLoading = false);

    // Optional toast/snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dashboard refreshed successfully!')),
    );
  }
}
