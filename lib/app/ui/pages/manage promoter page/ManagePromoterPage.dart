import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/components/add_promoter_dialog.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/request_promoter_details_page.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/request/save_promoter_request.dart';
import 'package:provider/provider.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/count_dashboard_provider.dart';
import 'package:promoter_ott/app/provider/promoter_list_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/widgets/custom_bar_graph.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:shimmer/shimmer.dart';
import '../promoter details page/promoter_details_page.dart';

class ManagePromoterPage extends StatefulWidget {
  const ManagePromoterPage({super.key});

  @override
  State<ManagePromoterPage> createState() => _ManagePromoterPageState();
}

class _ManagePromoterPageState extends State<ManagePromoterPage> {
  final TextEditingController searchController = TextEditingController();
  String selectedLevel = 'All';
  List<Map<String, dynamic>> graphData = [];
  String selectedRange = 'W';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchPromoters());
    fetchGraphData(range: selectedRange);
    searchController.addListener(() => _fetchPromoters());
  }

  Future<void> fetchGraphData({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    setState(() => isLoading = true);
    List<Map<String, dynamic>> data = [];

    data = await GraphProvider.getAllPromoterRevenueBarGraphData(
      startDate: startDate,
      endDate: endDate,
      isWeek: range == 'W',
      isMonth: range == 'M',
      isYear: range == 'Y',
    );

    setState(() {
      graphData = data;
      //log(graphData.toString());
      selectedRange = range;
      isLoading = false;
    });
  }

  void _fetchPromoters() async {
    final provider = Provider.of<PromoterListProvider>(context, listen: false);
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    provider.fetchPromoters(
      promoter!.id!,
      searchController.text.trim(),
      _mapLevelToApiValue(selectedLevel),
    );
  }

  String? _mapLevelToApiValue(String level) {
    switch (level) {
      case 'State Level':
        return 'state';
      case 'District Level':
        return 'district';
      case 'Taluka Level':
        return 'taluka';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;
    final currentLevel =
        Provider.of<PromoterProvider>(context, listen: false).getCurrentLevel();
    final countProvider =
        Provider.of<CountDashboardProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ResponsiveWidget.isMobile(context)
          ? _buildMobileLayout(theme, currentLevel)
          : _buildDesktopLayout(theme, currentLevel, countProvider),
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.primaryColor,
        tooltip: 'Add Promoter',
        onPressed: () {
          _openAddPromoterForm();
          _fetchPromoters();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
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

  void _onAddPromoter(SavePromoterRequest promoter) {
    final provider = Provider.of<PromoterProvider>(context, listen: false);
    provider.createPromoters(promoter);
  }

  Widget _buildMobileLayout(ThemeData theme, String level) {
    return Column(
      children: [
        if (level != "District") _buildLevelDropdown(theme, level),
        _buildSearchBar(theme),
        Expanded(child: _buildPromoterList(theme)),
      ],
    );
  }

  Widget _buildDesktopLayout(
      ThemeData theme, String level, CountDashboardProvider countProvider) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _buildStatistics(level, countProvider),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: CustomBarGraph(
                    title: 'Revenue Overview',
                    yAxisLabel: 'Revenue (₹)',
                    graphData: graphData,
                    metrics: level == 'National'
                        ? [
                            'Taluka Revenue',
                            'District Revenue',
                            'State Revenue'
                          ]
                        : level == 'State'
                            ? [
                                'Taluka Revenue',
                                'District Revenue',
                              ]
                            : level == 'District'
                                ? [
                                    'Taluka Revenue',
                                  ]
                                : [],
                    isWeek: true,
                    isMonth: false,
                    isYear: false,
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
                      //setModalState(() {});
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            children: [
              if (level != "District") _buildLevelDropdown(theme, level),
              _buildSearchBar(theme),
              Expanded(child: _buildPromoterList(theme)),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildStatistics(String level, CountDashboardProvider provider) {
    final stats = <Widget>[];

    if (level == "National") {
      stats.addAll([
        _buildStatisticCard('State Promoters', provider.totalStatePromoter),
        _buildStatisticCard(
            'District Promoters', provider.totalDistrictPromoter),
        _buildStatisticCard('Taluka Promoters', provider.totalTalukaPromoter),
      ]);
    } else if (level == "State") {
      stats.addAll([
        _buildStatisticCard(
            'District Promoters', provider.totalDistrictPromoter),
        _buildStatisticCard('Taluka Promoters', provider.totalTalukaPromoter),
      ]);
    } else if (level == "District") {
      stats.add(_buildStatisticCard(
          'Taluka Promoters', provider.totalTalukaPromoter));
    }

    return stats;
  }

  Widget _buildStatisticCard(String title, num value) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    return SizedBox(
      width: 200,
      child: Card(
        color: theme.cardColor,
        child: ListTile(
          title: Center(
            child: Text(title,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.canvasColor)),
          ),
          subtitle: Center(
            child: Text(value.toString(),
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: theme.primaryColor)),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelDropdown(ThemeData theme, String level) {
    final levels = ['All'];

    if (level == "National") {
      levels.addAll(['State Level', 'District Level', 'Taluka Level']);
    } else if (level == "State") {
      levels.addAll(['District Level', 'Taluka Level']);
    } else if (level == "District") {
      levels.add('Taluka Level');
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        width: 200,
        child: DropdownButtonFormField<String>(
          value: selectedLevel,
          onChanged: (newValue) {
            setState(() => selectedLevel = newValue!);
            _fetchPromoters();
          },
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: theme.cardColor,
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: theme.primaryColor),
            ),
          ),
          dropdownColor: theme.cardColor,
          items: levels
              .map((level) => DropdownMenuItem<String>(
                    value: level,
                    child:
                        Text(level, style: TextStyle(color: theme.canvasColor)),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: CustomTextField(
        controller: searchController,
        hintText: 'Search by name, email, or level...',
        textInputType: TextInputType.text,
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }

  Widget _buildPromoterList(ThemeData theme) {
    return Consumer<PromoterListProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Shimmer.fromColors(
                  baseColor: theme.cardColor,
                  highlightColor:
                      theme.scaffoldBackgroundColor.withOpacity(0.5),
                  child: Card(
                    color: theme.cardColor,
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                      ),
                      title: Container(
                        height: 12,
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 6),
                      ),
                      subtitle: Container(
                        height: 12,
                        color: Colors.white,
                        width: 150,
                      ),
                      trailing: Container(
                        width: 60,
                        height: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }

        if (provider.error != null) {
          return const Center(child: Text('Something went wrong'));
        }

        if (provider.promoters.isEmpty) {
          return const Center(child: Text('No promoters found.'));
        }

        // ✅ Add entry animation for list items
        return AnimationLimiter(
          child: ListView.builder(
            itemCount: provider.promoters.length,
            itemBuilder: (context, index) {
              final promoter = provider.promoters[index];
              final user = promoter.userId;

              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 400),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: Card(
                        color: theme.cardColor,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            ListTile(
                              leading: Hero(
                                tag: promoter.promoterName.toString(),
                                child: CircleAvatar(
                                  backgroundColor: theme.cardColor,
                                  backgroundImage: (user!
                                              .profilePhoto?.isNotEmpty ??
                                          false)
                                      ? NetworkImage(user.profilePhoto ?? '')
                                      : AssetImage(ImageConstant.profile),
                                ),
                              ),
                              title: Text(
                                promoter.promoterName ?? '',
                                style: TextStyle(
                                  color: theme.canvasColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    user.mobileNumber ?? '',
                                    style: TextStyle(
                                        color:
                                            theme.canvasColor.withOpacity(0.7)),
                                  ),
                                  const Text(' | '),
                                  Text(
                                    user.emailId ?? '',
                                    style: TextStyle(
                                        color:
                                            theme.canvasColor.withOpacity(0.7)),
                                  ),
                                ],
                              ),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RequestPromoterDetailPage(
                                    promoter: promoter,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 5,
                              top: 2,
                              child: Text(
                                "${(promoter.level ?? '').toUpperCase()} LEVEL",
                                style: TextStyle(
                                  color: theme.primaryColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
