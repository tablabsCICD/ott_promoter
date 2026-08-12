import 'dart:async';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/promoter_list_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/components/add_promoter_dialog.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/request_promoter_details_page.dart';
import 'package:promoter_ott/app/widgets/custom_bar_graph.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/app/widgets/profile_image_widget.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/data/models/request/save_promoter_request.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class ManagePromoterPage extends StatefulWidget {
  const ManagePromoterPage({super.key});

  @override
  State<ManagePromoterPage> createState() => _ManagePromoterPageState();
}

class _ManagePromoterPageState extends State<ManagePromoterPage> {
  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;

  String selectedLevel = 'All';
  String selectedRange = 'W';
  List<Map<String, dynamic>> _graphData = <Map<String, dynamic>>[];
  bool _isGraphLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAll();
    });
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    await _fetchPromoters();
    if (!mounted) return;
    if (!ResponsiveWidget.isMobile(context)) {
      await _fetchGraphData(range: selectedRange);
    }
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _fetchPromoters();
    });
  }

  Future<void> _fetchPromoters() async {
    final provider = context.read<PromoterListProvider>();
    final promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();

    if (promoter?.id == null) {
      if (mounted) {
        CustomToast.show(context, 'Promoter info not available.',
            isSuccess: false);
      }
      return;
    }

    await provider.fetchPromoters(
      promoter!.id!,
      searchController.text.trim(),
      _mapLevelToApiValue(selectedLevel),
    );
  }

  Future<void> _fetchGraphData({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (mounted) {
      setState(() => _isGraphLoading = true);
    }

    final data = await GraphProvider.getAllPromoterRevenueBarGraphData(
      startDate: startDate,
      endDate: endDate,
      isWeek: range == 'W',
      isMonth: range == 'M',
      isYear: range == 'Y',
    );

    if (!mounted) return;
    setState(() {
      _graphData = data;
      selectedRange = range;
      _isGraphLoading = false;
    });
  }

  String? _mapLevelToApiValue(String level) {
    switch (level) {
      case 'State Level':
        return 'state';
      case 'District Level':
        return 'district';
      case 'Taluka Level':
        return 'taluka';
      case 'Influencer Level':
        return 'influencer';
      default:
        return '';
    }
  }

  Future<void> _openAddPromoterForm() async {
    await _showAddPromoterDialog(context, _onAddPromoter);
    await _fetchPromoters();
  }

  Future<void> _showAddPromoterDialog(
      BuildContext context, void Function(SavePromoterRequest) onAdd) async {
    final currentLevel = context.read<PromoterProvider>().getCurrentLevel();
    await showDialog<void>(
      context: context,
      builder: (_) {
        return AddPromoterDialog(
          onAdd: onAdd,
          selectedPromoterLevel: currentLevel,
        );
      },
    );
  }

  void _onAddPromoter(SavePromoterRequest promoter) {
    context.read<PromoterProvider>().createPromoters(promoter);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;
    final level = context.watch<PromoterProvider>().getCurrentLevel();
    final promoterListProvider = context.watch<PromoterListProvider>();
    final showAnalytics = !ResponsiveWidget.isMobile(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.primaryColor,
        tooltip: 'Add Promoter',
        onPressed: _openAddPromoterForm,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(theme, level),
              if (showAnalytics) ...[
                const SizedBox(height: 12),
                _buildStatistics(theme, level, promoterListProvider.promoters),
                const SizedBox(height: 12),
                _buildGraphSection(theme, level),
              ],
              const SizedBox(height: 12),
              _buildListSection(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(ThemeData theme, String level) {
    final allowed = _allowedLevelsByCurrent(level);
    final levels = ['All', ...allowed];
    final currentSelected =
        levels.contains(selectedLevel) ? selectedLevel : levels.first;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Manage Promoters',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: theme.canvasColor,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _loadAll,
                icon: Icon(Icons.refresh, color: theme.primaryColor),
              ),
            ],
          ),
          if (ResponsiveWidget.isMobile(context)) ...[
            CustomTextField(
              controller: searchController,
              hintText: 'Search by name, email, mobile...',
              textInputType: TextInputType.text,
              prefixIcon: Icon(
                Icons.search,
                color: theme.canvasColor,
              ),
              isValidator: false,
            ),
            if (allowed.isNotEmpty)
              DropdownButtonFormField<String>(
                value: currentSelected,
                dropdownColor: theme.cardColor,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.scaffoldBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: levels
                    .map(
                      (e) => DropdownMenuItem<String>(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => selectedLevel = value);
                  _fetchPromoters();
                },
              ),
          ] else
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: searchController,
                    hintText: 'Search by name, email, mobile...',
                    textInputType: TextInputType.text,
                    prefixIcon: Icon(
                      Icons.search,
                      color: theme.canvasColor,
                    ),
                    isValidator: false,
                  ),
                ),
                if (allowed.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      value: currentSelected,
                      dropdownColor: theme.cardColor,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: theme.scaffoldBackgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: levels
                          .map(
                            (e) => DropdownMenuItem<String>(
                              value: e,
                              child: Text(e),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => selectedLevel = value);
                        _fetchPromoters();
                      },
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  List<String> _allowedLevelsByCurrent(String level) {
    if (level == 'National') {
      return ['State Level', 'District Level', 'Taluka Level', 'Influencer Level'];
    }
    if (level == 'State') {
      return ['District Level', 'Taluka Level', 'Influencer Level'];
    }
    if (level == 'District') {
      return ['Taluka Level', 'Influencer Level'];
    }
    if (level == 'Taluka') {
      return ['Influencer Level'];
    }
    return [];
  }

  Widget _buildStatistics(
      ThemeData theme, String level, List<PromoterObject> promoters) {
    final stats = <Map<String, dynamic>>[];
    final stateCount = _countByLevel(promoters, 'State');
    final districtCount = _countByLevel(promoters, 'District');
    final talukaCount = _countByLevel(promoters, 'Taluka');
    final influencerCount = _countByLevel(promoters, 'Influencer');

    if (level == 'National') {
      stats.addAll([
        {'title': 'State Promoters', 'value': stateCount},
        {'title': 'District Promoters', 'value': districtCount},
        {'title': 'Taluka Promoters', 'value': talukaCount},
        {'title': 'Influencer Promoters', 'value': influencerCount},
      ]);
    } else if (level == 'State') {
      stats.addAll([
        {'title': 'District Promoters', 'value': districtCount},
        {'title': 'Taluka Promoters', 'value': talukaCount},
        {'title': 'Influencer Promoters', 'value': influencerCount},
      ]);
    } else if (level == 'District') {
      stats.addAll([
        {'title': 'Taluka Promoters', 'value': talukaCount},
        {'title': 'Influencer Promoters', 'value': influencerCount},
      ]);
    } else {
      stats.addAll([
        {'title': 'Influencer Promoters', 'value': influencerCount},
      ]);
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: stats
          .map(
            (item) => Container(
              width: 230,
              height: 100,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: theme.canvasColor.withValues(alpha: 0.14)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'] as String,
                    style: TextStyle(
                      color: theme.canvasColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${item['value']}',
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  int _countByLevel(List<PromoterObject> promoters, String level) {
    return promoters
        .where((promoter) =>
            (promoter.level ?? '').trim().toLowerCase() == level.toLowerCase())
        .length;
  }

  Widget _buildGraphSection(ThemeData theme, String level) {
    return Container(
      height: 430,
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: _isGraphLoading
          ? Center(child: CircularProgressIndicator(color: theme.primaryColor))
          : CustomBarGraph(
              title: 'Revenue Overview',
              yAxisLabel: 'Revenue (INR)',
              graphData: _graphData,
              metrics: level == 'National'
                  ? ['Taluka Revenue', 'District Revenue', 'State Revenue']
                  : level == 'State'
                      ? ['Taluka Revenue', 'District Revenue']
                      : ['Taluka Revenue'],
              isWeek: selectedRange == 'W',
              isMonth: selectedRange == 'M',
              isYear: selectedRange == 'Y',
              onRangeSelected: (
                  {required String range,
                  DateTime? startDate,
                  DateTime? endDate}) async {
                await _fetchGraphData(
                  range: range,
                  startDate: startDate,
                  endDate: endDate,
                );
              },
            ),
    );
  }

  Widget _buildListSection(ThemeData theme) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 360),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Consumer<PromoterListProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    provider.error ?? 'Something went wrong',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _fetchPromoters,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.promoters.isEmpty) {
            return const Center(child: Text('No promoters found.'));
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.promoters.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final promoter = provider.promoters[index];
              User? user = promoter.userId;

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestPromoterDetailPage(
                        promoter: promoter,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.canvasColor.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    children: [
                      ProfileImageWidget(
                        imageUrl: user?.profilePhoto,
                        radius: 22,
                        backgroundColor: theme.cardColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (promoter.promoterName ?? '').trim().isEmpty
                                  ? 'Unnamed Promoter'
                                  : promoter.promoterName!,
                              style: TextStyle(
                                color: theme.canvasColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            // Text(
                            //   '${user?.mobileNumber ?? 'N/A'}  | ${user!.emailId!.isEmpty ? 'No Email' : user.emailId ?? 'No Email'}',
                            //   maxLines: 1,
                            //   overflow: TextOverflow.ellipsis,
                            //   style: TextStyle(
                            //     color: theme.canvasColor.withValues(alpha: 0.7),
                            //     fontSize: 12,
                            //   ),
                            // ),
                            Text(
                              _locationText(promoter),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: theme.canvasColor.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: Text(
                          promoter.level ?? 'N/A',
                          style: TextStyle(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _locationText(PromoterObject user) {
    final locationParts = [
      user.location?.taluka,
      user.location?.district,
      user.location?.state,
      user.location?.country,
    ].where((e) => (e ?? '').trim().isNotEmpty).toList();

    if (locationParts.isEmpty) return 'Unknown Location';
    return locationParts.join(', ');
  }
}
