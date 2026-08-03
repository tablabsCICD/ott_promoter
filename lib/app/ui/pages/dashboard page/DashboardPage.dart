import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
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
import 'package:promoter_ott/data/models/response/promoter_dashboard_overview.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.onNavigateToDrawerPage});

  final ValueChanged<String>? onNavigateToDrawerPage;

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
              _buildPartnerOverview(theme, countProvider, isMobile: isMobile),
              const SizedBox(height: 12),
              _buildQuickActions(theme, userProvider),
              const SizedBox(height: 12),
              _buildRecentActivity(theme, countProvider),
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
                      fullName.isEmpty
                          ? 'Hello, Partner!'
                          : 'Hello, $fullName!',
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
                      'Welcome back · $promoterLevel Promoter',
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

  Widget _buildPartnerOverview(
    ThemeData theme,
    CountDashboardProvider provider, {
    required bool isMobile,
  }) {
    final overview = provider.overview;
    final currency = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '\u20B9',
      decimalDigits: 2,
    );
    final count = NumberFormat.decimalPattern('en_IN');
    final metrics = [
      (
        'Total Users',
        count.format(overview.totalUsers),
        Icons.person_add_alt_1_rounded
      ),
      (
        'Total Purchases',
        count.format(overview.totalPurchases),
        Icons.ads_click_rounded
      ),
      (
        'Total Gross Revenue',
        currency.format(overview.promoterGrossAmount),
        Icons.play_circle_outline
      ),
      (
        'Total Net Revenue',
        currency.format(overview.finalPayableAmount),
        Icons.savings_outlined
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 155),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.primaryColor.withValues(alpha: .92),
                theme.primaryColor.withValues(alpha: .58),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: theme.primaryColor.withValues(alpha: .22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: provider.isOverviewLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Final Payable Amount',
                              style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 8),
                          Text(
                            currency.format(overview.finalPayableAmount),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${currency.format(overview.thisMonthFinalPayableAmount)} this month',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.trending_up_rounded,
                        color: Colors.white.withValues(alpha: .75), size: 58),
                  ],
                ),
        ),
        if (provider.overviewError != null) ...[
          const SizedBox(height: 8),
          Text(
            provider.overviewError!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 12),
        LayoutBuilder(builder: (_, constraints) {
          final columns = constraints.maxWidth >= 850 ? 4 : 2;
          final gap = 10.0;
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: metrics
                .map((metric) => SizedBox(
                      width: width,
                      height: isMobile ? 104 : 116,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: theme.dividerColor.withValues(alpha: .4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(metric.$3,
                                  size: 19, color: theme.primaryColor),
                              const Spacer(),
                              Icon(Icons.chevron_right,
                                  size: 17, color: theme.hintColor),
                            ]),
                            const Spacer(),
                            Text(metric.$1,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: theme.hintColor)),
                            const SizedBox(height: 3),
                            Text(metric.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          );
        }),
      ],
    );
  }

  Widget _buildQuickActions(ThemeData theme, UserProvider userProvider) {
    final actions = [
      (
        'Share Link',
        Icons.share_outlined,
        () => ShowReferralQr.show(context, userProvider.userObject)
      ),
      (
        'Add User',
        Icons.person_add_alt_1_outlined,
        () => showDialog<void>(
            context: context, builder: (_) => const AddUserPage())
      ),
      (
        'Transactions',
        Icons.bar_chart_rounded,
        widget.onNavigateToDrawerPage == null
            ? () => Navigator.pushNamed(context, AppRoutes.transaction)
            : () => widget.onNavigateToDrawerPage!('Transaction')
      ),
      (
        'Payouts',
        Icons.account_balance_wallet_outlined,
        widget.onNavigateToDrawerPage == null
            ? () => Navigator.pushNamed(context, AppRoutes.settlement)
            : () => widget.onNavigateToDrawerPage!('Settlements')
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: .4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Quick Actions',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        Row(
          children: actions
              .map((action) => Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: action.$3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: .09),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(action.$2, color: theme.primaryColor),
                          ),
                          const SizedBox(height: 7),
                          Text(action.$1,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall),
                        ]),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ]),
    );
  }

  Widget _buildRecentActivity(
      ThemeData theme, CountDashboardProvider provider) {
    final activities = provider.overview.recentActivities;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: .4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Recent Activity',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (activities.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: Text('No recent activity available.',
                  style: TextStyle(color: theme.hintColor)),
            ),
          )
        else
          ...activities
              .take(5)
              .map((activity) => _activityTile(theme, activity)),
      ]),
    );
  }

  Widget _activityTile(ThemeData theme, PromoterDashboardActivity activity) {
    final isSignup = activity.type.toUpperCase() == 'SIGNUP';
    final currency = NumberFormat.currency(
        locale: 'en_IN', symbol: '\u20B9', decimalDigits: 2);
    final time = activity.occurredAt == null
        ? activity.subtitle
        : _dateTimeText(
            DateTime.fromMillisecondsSinceEpoch(activity.occurredAt!));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        CircleAvatar(
          backgroundColor: theme.primaryColor.withValues(alpha: .1),
          child: Icon(
            isSignup ? Icons.person_add_alt_1 : Icons.play_arrow_rounded,
            color: theme.primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(activity.title + ' - ' + activity.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(time,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.hintColor)),
          ]),
        ),
        if (activity.amount != 0)
          Text('+ ${currency.format(activity.amount)}',
              style: const TextStyle(
                  color: Colors.green, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  // Retained for compatibility with the previous desktop dashboard layout.
  // ignore: unused_element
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

  // Retained for compatibility with the previous mobile dashboard layout.
  // ignore: unused_element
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
    await countProvider.getPromoterDashboardOverview();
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
    final isTalukaPromoter = promoterLevel.trim().toLowerCase() == 'taluka';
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
        //  if (accessControlProvider.canAddUsers)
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
        if (!isTalukaPromoter) ...[
          SpeedDialChild(
            child: const Icon(Icons.supervisor_account, color: Colors.white),
            label: 'Add Promoter',
            labelStyle: const TextStyle(color: Colors.white),
            labelBackgroundColor: theme.primaryColor,
            backgroundColor: theme.primaryColor,
            onTap: _openAddPromoterForm,
          ),
          SpeedDialChild(
            child: const Icon(Icons.supervisor_account, color: Colors.white),
            label: 'Add Promoter With User',
            labelStyle: const TextStyle(color: Colors.white),
            labelBackgroundColor: theme.primaryColor,
            backgroundColor: theme.primaryColor,
            onTap: _openAddPromoterWithUserForm,
          ),
        ],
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

  // Retained for the legacy metric graph dialog.
  // ignore: unused_element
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
        title: 'Total Revenue',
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
