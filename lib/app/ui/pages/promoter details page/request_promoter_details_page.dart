import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/summary_access_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/components/buildList.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/components/stat_tile.dart';
import 'package:promoter_ott/app/ui/pages/promoter_summary_listpage.dart/promoter_summary_list.dart';
import 'package:promoter_ott/app/widgets/CustomLineGraph.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class RequestPromoterDetailPage extends StatefulWidget {
  final PromoterObject promoter;

  const RequestPromoterDetailPage({super.key, required this.promoter});

  @override
  State<RequestPromoterDetailPage> createState() =>
      _RequestPromoterDetailPageState();
}

class _RequestPromoterDetailPageState extends State<RequestPromoterDetailPage> {
  List<Map<String, dynamic>> graphData = [];
  String selectedRange = 'W';
  bool isLoading = false;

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
    if (userIdhh == null) {
      setState(() {
        graphData = [];
        selectedRange = range;
        isLoading = false;
      });
      return;
    }

    setState(() => isLoading = true);

    final data = await GraphProvider.getTotalPromotersRevenueByUserId(
      userId: userIdhh.toString(),
      startDate: startDate,
      endDate: endDate,
      isWeek: range == 'W',
      isMonth: range == 'M',
      isYear: range == 'Y',
    );

    if (!mounted) return;
    setState(() {
      graphData = data;
      selectedRange = range;
      isLoading = false;
    });
  }

  // Show reason input dialog
  Future<void> showReasonDialog(BuildContext context) async {
    final TextEditingController reasonController = TextEditingController();
    final provider = Provider.of<SummaryAccessProvider>(context, listen: false);
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Request Promoters Summary"),
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: ResponsiveWidget.isMobile(context) ? 18 : 24,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width:
                    ResponsiveWidget.isMobile(context) ? double.infinity : 400,
                child: Text(
                  'Once approved, you will be able to view the recipient promoter’s profile only one time.',
                  style: TextStyle(
                    color: theme.primaryColor,
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              TextFormField(
                controller: reasonController,
                cursorColor: theme.primaryColor,
                maxLength: 250,
                maxLines: 3,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.cardColor,
                  hintText: 'Enter a brief reason',
                  hintStyle: const TextStyle(fontSize: 14),
                  // Border properties
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Colors.grey[400]!), // Default border color
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Colors.grey[400]!), // Border color when enabled
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: theme.primaryColor,
                        width: 2), // Border color when focused
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text(
                "Cancel",
                style: TextStyle(color: theme.canvasColor, fontSize: 14),
              ),
            ),
            TextButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) {
                  CustomToast.show(context, 'Please enter a reason',
                      isSuccess: false);
                  return;
                }
                Navigator.pop(context, reasonController.text.trim());
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PromoterSummaryList(),
                  ),
                );
                //pop again and then navigate
              },
              child: Text(
                "Ask",
                style: TextStyle(color: theme.primaryColor, fontSize: 14),
              ),
            ),
          ],
        );
      },
    );

    // Handle after dialog closes
    if (result != null && result.isNotEmpty) {
      await provider.requestAccess(
        widget.promoter.id!,
        result,
      );
      CustomToast.show(context, 'Request sent successfully.', isSuccess: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;
    final promoterProvider = Provider.of<PromoterProvider>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text(
          'Joining Date: ${widget.promoter.createdDate?.toString().split(" ").first ?? "-"}',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          updateData();
          await fetchGraphData(range: selectedRange);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildProfileHeader(theme),
              const SizedBox(height: 12),
              _buildAnalytics(theme),
              const SizedBox(height: 12),
              _buildDetailsSection(theme),
              const SizedBox(height: 12),
              _buildSummaryStats(theme, promoterProvider),
              const SizedBox(height: 12),
              _buildReferralSection(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(ThemeData theme) {
    final user = widget.promoter.userId;
    final displayName = _displayName;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Hero(
            tag: widget.promoter.promoterName ?? displayName,
            child: CircleAvatar(
              radius: ResponsiveWidget.isMobile(context) ? 46 : 54,
              backgroundColor: theme.scaffoldBackgroundColor,
              backgroundImage: (user?.profilePhoto ?? '').isNotEmpty
                  ? NetworkImage(user!.profilePhoto!)
                  : AssetImage(ImageConstant.profile) as ImageProvider,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.canvasColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${widget.promoter.level ?? 'N/A'} Level Promoter',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.canvasColor.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(theme, Icons.badge_outlined, 'ID ${widget.promoter.id ?? '-'}'),
              _chip(theme, Icons.verified_outlined,
                  widget.promoter.active == false ? 'Inactive' : 'Active'),
              _chip(theme, Icons.qr_code_rounded,
                  user?.refferCode?.isNotEmpty == true
                      ? user!.refferCode!
                      : 'No referral code'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalytics(ThemeData theme) {
    return Container(
      height: ResponsiveWidget.isMobile(context) ? 380 : 430,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: isLoading
          ? Center(child: CircularProgressIndicator(color: theme.primaryColor))
          : CustomLineGraph(
              title: 'Revenue Analytics',
              yAxisLabel: 'Revenue',
              graphData: graphData,
              metrics: const ['value'],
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
                  range: range,
                  startDate: startDate,
                  endDate: endDate,
                );
              },
            ),
    );
  }

  Widget _buildDetailsSection(ThemeData theme) {
    final user = widget.promoter.userId;
    final details = [
      _DetailItem(Icons.person_outline, 'Promoter Name', _displayName),
      _DetailItem(Icons.phone_outlined, 'Mobile', _safe(user?.mobileNumber)),
      _DetailItem(Icons.email_outlined, 'Email', _safe(user?.emailId)),
      _DetailItem(Icons.account_tree_outlined, 'Level',
          '${_safe(widget.promoter.level)} Level'),
      _DetailItem(Icons.location_on_outlined, 'Location', _locationText),
      _DetailItem(Icons.calendar_month_outlined, 'Joining Date',
          widget.promoter.createdDate?.toString().split(' ').first ?? '-'),
      _DetailItem(Icons.assignment_ind_outlined, 'Role',
          _safe(widget.promoter.role ?? user?.role?.join(', '))),
      _DetailItem(Icons.info_outline, 'Status', _safe(widget.promoter.status)),
      _DetailItem(Icons.numbers_outlined, 'Reporting Promoter',
          _safe(widget.promoter.promoterId?.toString())),
      _DetailItem(Icons.qr_code_2_outlined, 'Referral Code',
          _safe(user?.refferCode)),
      _DetailItem(Icons.person_add_alt, 'Referred By',
          _safe(user?.refferedBy)),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(theme, 'Promoter Details', Icons.assignment_outlined),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 720;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: details
                    .map(
                      (item) => _detailTile(
                        theme,
                        item,
                        isWide
                            ? (constraints.maxWidth - 20) / 3
                            : constraints.maxWidth,
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStats(
    ThemeData theme,
    PromoterProvider promoterProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(theme, 'Summary', Icons.query_stats_outlined),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Refers',
                  value: promoterProvider.refer ?? '0',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Incentive',
                  value: promoterProvider.incentive ?? '0',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Revenue',
                  value: promoterProvider.revenue ?? '0',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReferralSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(theme, 'Referral Network', Icons.groups_outlined),
          const SizedBox(height: 12),
          SizedBox(
            height: ResponsiveWidget.isMobile(context) ? 420 : 520,
            child: BuildList(widget.promoter),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(ThemeData theme, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: theme.primaryColor, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: theme.canvasColor,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _chip(ThemeData theme, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: theme.primaryColor),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: theme.canvasColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailTile(ThemeData theme, _DetailItem item, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, color: theme.primaryColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    color: theme.canvasColor.withValues(alpha: 0.66),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.value,
                  style: TextStyle(
                    color: theme.canvasColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get _displayName {
    final user = widget.promoter.userId;
    final userName = '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
    if (userName.isNotEmpty) return userName;
    final promoterName = (widget.promoter.promoterName ?? '').trim();
    return promoterName.isEmpty ? 'Unnamed Promoter' : promoterName;
  }

  String get _locationText {
    final location = widget.promoter.location;
    final parts = [
      location?.taluka,
      location?.district,
      location?.state,
      location?.country,
    ].where((item) => (item ?? '').trim().isNotEmpty).toList();
    return parts.isEmpty ? '-' : parts.join(', ');
  }

  String _safe(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? '-' : text;
  }
}

class _DetailItem {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem(this.icon, this.label, this.value);
}
