import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/access_control_provider.dart';
import 'package:promoter_ott/app/provider/count_dashboard_provider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/app/provider/settlement_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/components/add_promoter_dialog.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/components/add_promoter_with_user_dialog.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/components/AddUserPage.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/component/show_qr.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/components/settlementCards.dart';
import 'package:promoter_ott/app/widgets/CustomLineGraph.dart';
import 'package:promoter_ott/app/widgets/LocationFilterWidget.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/request/save_promoter_request.dart';
import 'package:promoter_ott/data/models/request/save_promoter_with_user_request.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Map<String, dynamic>> _revenueGraphData = <Map<String, dynamic>>[];
  String _revenueRange = 'W';

  bool _isRefreshing = false;
  bool _isRevenueLoading = false;

  DateTime? _lastRefreshed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshDashboard(showSuccessMessage: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;
    final settlementProvider = context.watch<SettlementProvider>();
    final countProvider = context.watch<CountDashboardProvider>();
    final userProvider = context.watch<UserProvider>();
    final promoterProvider = context.watch<PromoterProvider>();
    final promoterLevel = promoterProvider.getCurrentLevel();

    final List<SettlementRecord> settlementsList = settlementProvider.records;
    final metrics = _buildMetrics(countProvider, promoterLevel);
    final isMobile = ResponsiveWidget.isMobile(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: _buildSpeedDial(context, theme, promoterLevel),
      body: RefreshIndicator(
        onRefresh: () => _refreshDashboard(showSuccessMessage: false),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(12, isMobile ? 8 : 12, 12, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(
                theme: theme,
                userProvider: userProvider,
                promoterLevel: promoterLevel,
              ),
              const SizedBox(height: 12),
              if (isMobile)
                _buildMobileBentoMetrics(theme: theme, metrics: metrics)
              else
                _buildMetricsSection(theme: theme, metrics: metrics),
              const SizedBox(height: 12),
              _buildRevenueSection(theme, isMobile: isMobile),
              const SizedBox(height: 12),
              _buildSettlementSection(theme, settlementsList),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard({
    required ThemeData theme,
    required UserProvider userProvider,
    required String promoterLevel,
  }) {
    final profilePhoto = (userProvider.userObj.profilePhoto ?? '').trim();
    final fullName =
        '${userProvider.userObj.firstName ?? ''} ${userProvider.userObj.lastName ?? ''}'
            .trim();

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
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.scaffoldBackgroundColor,
                backgroundImage:
                    profilePhoto.isNotEmpty ? NetworkImage(profilePhoto) : null,
                child: profilePhoto.isEmpty
                    ? Icon(Icons.person, size: 30, color: theme.primaryColor)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isEmpty ? 'Promoter Dashboard' : fullName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.primaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$promoterLevel Promoter',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.canvasColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  ShowReferralQr.show(context, userProvider.userObject);
                },
                icon: Icon(
                  Icons.qr_code,
                  color: theme.primaryColor,
                ),
              ),
              IconButton(
                tooltip: 'Refresh dashboard',
                onPressed: _isRefreshing ? null : _refreshDashboard,
                icon: _isRefreshing
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.primaryColor,
                        ),
                      )
                    : Icon(Icons.refresh, color: theme.primaryColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Align(
            alignment: Alignment.centerLeft,
            child: LocationFilterWidget(),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              _lastRefreshed == null
                  ? 'Last refreshed: --'
                  : 'Last refreshed: ${_dateTimeText(_lastRefreshed!)}',
              style: TextStyle(
                fontSize: 12,
                color: theme.canvasColor.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsSection({
    required ThemeData theme,
    required List<_MetricCardData> metrics,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview Metrics',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.canvasColor,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: metrics
                .map(
                  (metric) => SizedBox(
                    width: 280,
                    height: 120,
                    child: _buildMetricCard(theme: theme, metric: metric),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBentoMetrics({
    required ThemeData theme,
    required List<_MetricCardData> metrics,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardGap = 8.0;
          final cardWidth = (constraints.maxWidth - cardGap) / 2;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Overview Metrics',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: theme.canvasColor,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: cardGap,
                runSpacing: cardGap,
                children: List.generate(metrics.length, (index) {
                  final metric = metrics[index];
                  final isHero = index == 0;
                  final isWide = isHero || (index % 5 == 0 && index > 0);

                  return SizedBox(
                    width: isWide ? constraints.maxWidth : cardWidth,
                    height: isHero ? 132 : 118,
                    child: _buildMetricCard(theme: theme, metric: metric),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricCard({
    required ThemeData theme,
    required _MetricCardData metric,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openMetricGraph(metric),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.canvasColor.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(metric.icon, color: theme.primaryColor, size: 18),
                const Spacer(),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 14,
                  color: theme.canvasColor.withValues(alpha: 0.4),
                ),
              ],
            ),
            const Spacer(),
            Text(
              metric.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.canvasColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              metric.value,
              style: TextStyle(
                color: theme.primaryColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueSection(ThemeData theme, {required bool isMobile}) {
    return Container(
      width: double.infinity,
      height: isMobile ? 420 : 470,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Revenue Analytics',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.canvasColor,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildRevenueGraph(title: 'Revenue Trend'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettlementSection(
      ThemeData theme, List<SettlementRecord> settlementsList) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settlement Overview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.canvasColor,
            ),
          ),
          const SizedBox(height: 8),
          SettlementCard(settlementsData: settlementsList),
        ],
      ),
    );
  }

  Widget _buildRevenueGraph({required String title}) {
    return CustomLineGraph(
      showTotal: true,
      title: title,
      yAxisLabel: '',
      graphData: _revenueGraphData,
      metrics: const ['value'],
      isWeek: _revenueRange == 'W',
      isMonth: _revenueRange == 'M',
      isYear: _revenueRange == 'Y',
      isLoading: _isRevenueLoading,
      onRangeSelected: (
          {required String range,
          DateTime? startDate,
          DateTime? endDate}) async {
        await _fetchRevenueGraph(
          range: range,
          startDate: startDate,
          endDate: endDate,
        );
      },
    );
  }

  Future<void> _openMetricGraph(_MetricCardData metric) async {
    final initialData = await _fetchMetricData(
        graphCode: metric.graphCode, range: _revenueRange);
    if (!mounted) return;

    String modalRange = _revenueRange;
    bool modalLoading = false;
    List<Map<String, dynamic>> modalGraphData = initialData;

    showDialog<void>(
      context: context,
      builder: (_) {
        final theme = context.read<ThemeProvider>().getTheme;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              insetPadding: const EdgeInsets.all(24),
              backgroundColor: theme.cardColor,
              child: SizedBox(
                width: 900,
                height: 520,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Stack(
                    children: [
                      CustomLineGraph(
                        showTotal: true,
                        title: metric.title,
                        yAxisLabel: '',
                        graphData: modalGraphData,
                        metrics: const ['value'],
                        isWeek: modalRange == 'W',
                        isMonth: modalRange == 'M',
                        isYear: modalRange == 'Y',
                        isLoading: modalLoading,
                        onRangeSelected: (
                            {required String range,
                            DateTime? startDate,
                            DateTime? endDate}) async {
                          setModalState(() => modalLoading = true);
                          final data = await _fetchMetricData(
                            graphCode: metric.graphCode,
                            range: range,
                            startDate: startDate,
                            endDate: endDate,
                          );
                          if (!context.mounted) return;
                          setModalState(() {
                            modalGraphData = data;
                            modalRange = range;
                            modalLoading = false;
                          });
                        },
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _fetchMetricData({
    required String graphCode,
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final locationProvider = context.read<LocationFilterProvider>();

    switch (graphCode) {
      case '1':
        return GraphProvider.getUserGraphDataWithLocation(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
      case '2':
        return GraphProvider.getTotalIncentiveGraphWithLocation(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
      case '3':
        return GraphProvider.getTotalTalukaPromotersGraphData(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
      case '4':
        return GraphProvider.getTotalDistrictPromotersGraphData(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
      case '5':
        return GraphProvider.getTotalStatePromotersGraphData(
          startDate: startDate,
          endDate: endDate,
          isWeek: range == 'W',
          isMonth: range == 'M',
          isYear: range == 'Y',
          locationFilterProvider: locationProvider,
        );
      default:
        return <Map<String, dynamic>>[];
    }
  }

  Future<void> _fetchRevenueGraph({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final locationProvider = context.read<LocationFilterProvider>();
    if (mounted) {
      setState(() => _isRevenueLoading = true);
    }

    final data = await GraphProvider.getTotalRevenueGraphWithLocation(
      startDate: startDate,
      endDate: endDate,
      isWeek: range == 'W',
      isMonth: range == 'M',
      isYear: range == 'Y',
      locationFilterProvider: locationProvider,
    );

    if (!mounted) return;
    setState(() {
      _revenueGraphData = data;
      _revenueRange = range;
      _isRevenueLoading = false;
    });
  }

  Future<void> _refreshDashboard({bool showSuccessMessage = true}) async {
    if (mounted) setState(() => _isRefreshing = true);

    final locationProvider = context.read<LocationFilterProvider>();
    final countProvider = context.read<CountDashboardProvider>();
    final settlementProvider = context.read<SettlementProvider>();
    final userProvider = context.read<UserProvider>();

    await locationProvider.loadFilters();
    await countProvider.getDashboardData(
        locationFilterProvider: locationProvider);
    await settlementProvider.fetchSettlementRecords();
    await userProvider.setValue();
    await _fetchRevenueGraph(range: _revenueRange);

    if (!mounted) return;
    setState(() {
      _lastRefreshed = DateTime.now();
      _isRefreshing = false;
    });

    if (showSuccessMessage) {
      CustomToast.show(context, 'Dashboard refreshed successfully.',
          isSuccess: true);
    }
  }

  SpeedDial _buildSpeedDial(
    BuildContext context,
    ThemeData theme,
    String promoterLevel,
  ) {
    final accessControlProvider = Provider.of<AccessControlProvider>(context);

    return SpeedDial(
      tooltip: 'options',
      icon: Icons.menu,
      activeIcon: Icons.close,
      backgroundColor: theme.primaryColor,
      foregroundColor: Colors.white,
      overlayColor: Colors.black,
      overlayOpacity: 0.5,
      spacing: 12,
      spaceBetweenChildren: 10,
      children: [
        if (accessControlProvider.canAddUsers)
          SpeedDialChild(
            child: const Icon(Icons.people_alt_rounded, color: Colors.white),
            label: 'Add User',
            labelStyle: const TextStyle(color: Colors.white),
            labelBackgroundColor: theme.primaryColor,
            backgroundColor: theme.primaryColor,
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => const AddUserPage(),
            ),
          ),
        if (accessControlProvider.canAddPromoters)
          SpeedDialChild(
            child: const Icon(Icons.supervisor_account, color: Colors.white),
            label: 'Add Promoter',
            labelStyle: const TextStyle(color: Colors.white),
            labelBackgroundColor: theme.primaryColor,
            backgroundColor: theme.primaryColor,
            onTap: _openAddPromoterForm,
          ),
        if (accessControlProvider.canAddUsers &&
            accessControlProvider.canAddPromoters)
          SpeedDialChild(
            child: const Icon(Icons.supervisor_account, color: Colors.white),
            label: 'Add Promoter With User',
            labelStyle: const TextStyle(color: Colors.white),
            labelBackgroundColor: theme.primaryColor,
            backgroundColor: theme.primaryColor,
            onTap: _openAddPromoterWithUserForm,
          ),
        SpeedDialChild(
          child: const Icon(Icons.refresh_sharp, color: Colors.white),
          label: 'Refresh',
          labelStyle: const TextStyle(color: Colors.white),
          labelBackgroundColor: theme.primaryColor,
          backgroundColor: theme.primaryColor,
          onTap: _refreshDashboard,
        ),
      ],
    );
  }

  List<_MetricCardData> _buildMetrics(
      CountDashboardProvider provider, String level) {
    final List<_MetricCardData> base = [
      _MetricCardData(
        title: 'Total Users',
        value: provider.totalUser.toString(),
        graphCode: '1',
        icon: Icons.people,
      ),
      _MetricCardData(
        title: 'Total Incentive',
        value: provider.totalIncentive.toString(),
        graphCode: '2',
        icon: Icons.payments,
      ),
    ];

    if (level == 'National') {
      return [
        ...base,
        _MetricCardData(
          title: 'Taluka Promoters',
          value: provider.totalTalukaPromoter.toString(),
          graphCode: '3',
          icon: Icons.map,
        ),
        _MetricCardData(
          title: 'District Promoters',
          value: provider.totalDistrictPromoter.toString(),
          graphCode: '4',
          icon: Icons.domain,
        ),
        _MetricCardData(
          title: 'State Promoters',
          value: provider.totalStatePromoter.toString(),
          graphCode: '5',
          icon: Icons.public,
        ),
      ];
    }

    if (level == 'State') {
      return [
        ...base,
        _MetricCardData(
          title: 'Taluka Promoters',
          value: provider.totalTalukaPromoter.toString(),
          graphCode: '3',
          icon: Icons.map,
        ),
        _MetricCardData(
          title: 'District Promoters',
          value: provider.totalDistrictPromoter.toString(),
          graphCode: '4',
          icon: Icons.domain,
        ),
      ];
    }

    if (level == 'District') {
      return [
        ...base,
        _MetricCardData(
          title: 'Taluka Promoters',
          value: provider.totalTalukaPromoter.toString(),
          graphCode: '3',
          icon: Icons.map,
        ),
      ];
    }

    return base;
  }

  void _showAddPromoterDialog(
      BuildContext context, void Function(SavePromoterRequest) onAdd) {
    final currentLevel = context.read<PromoterProvider>().getCurrentLevel();
    showDialog<void>(
      context: context,
      builder: (_) {
        return AddPromoterDialog(
          onAdd: onAdd,
          selectedPromoterLevel: currentLevel,
        );
      },
    );
  }

  void _openAddPromoterForm() {
    _showAddPromoterDialog(context, _onAddPromoter);
  }

  void _openAddPromoterWithUserForm() {
    showAddPromoterWithUserDialog(context, _onAddPromoterWithUser);
  }

  void _onAddPromoter(SavePromoterRequest promoter) {
    context.read<PromoterProvider>().createPromoters(promoter);
  }

  Future<Map<String, dynamic>> _onAddPromoterWithUser(
      SavePromoterWithUserRequest promoter) async {
    return context.read<PromoterProvider>().createPromotersWithUser(promoter);
  }

  String _dateTimeText(DateTime value) {
    final m = value.month.toString().padLeft(2, '0');
    final d = value.day.toString().padLeft(2, '0');
    final h = value.hour.toString().padLeft(2, '0');
    final min = value.minute.toString().padLeft(2, '0');
    return '${value.year}-$m-$d $h:$min';
  }
}

class _MetricCardData {
  final String title;
  final String value;
  final String graphCode;
  final IconData icon;

  const _MetricCardData({
    required this.title,
    required this.value,
    required this.graphCode,
    required this.icon,
  });
}
