import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/promoter_percentage_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/data/models/response/promoter_percentage_model.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class PromoterPercentagePage extends StatefulWidget {
  const PromoterPercentagePage({super.key});

  @override
  State<PromoterPercentagePage> createState() => _PromoterPercentagePageState();
}

class _PromoterPercentagePageState extends State<PromoterPercentagePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  Future<void> _load() async {
    final level = context.read<PromoterProvider>().getCurrentLevel();
    await context.read<PromoterPercentageProvider>().fetchPercentages(level);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;
    final level = context.watch<PromoterProvider>().getCurrentLevel();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Consumer<PromoterPercentageProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            onRefresh: _load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme, level),
                  const SizedBox(height: 12),
                  if (provider.isLoading)
                    SizedBox(
                      height: 280,
                      child: Center(
                        child:
                            CircularProgressIndicator(color: theme.primaryColor),
                      ),
                    )
                  else if (provider.errorMessage != null)
                    _buildError(theme, provider.errorMessage!)
                  else ...[
                    _buildLatestCard(theme, provider.latest, level),
                    const SizedBox(height: 12),
                    _buildHistory(theme, provider.history),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, String level) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Icon(Icons.percent_rounded, color: theme.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Percentage',
                  style: TextStyle(
                    color: theme.canvasColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$level level percentage assigned by admin',
                  style: TextStyle(
                    color: theme.canvasColor.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _load,
            icon: Icon(Icons.refresh, color: theme.primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildError(ThemeData theme, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline, color: theme.primaryColor, size: 34),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.canvasColor),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestCard(
    ThemeData theme,
    PromoterPercentage? latest,
    String level,
  ) {
    final percentage = latest ??
        PromoterPercentage(
          level: level,
          viewsPercentage: 0,
          newUserPercentage: 0,
          shortPurchasePercentage: 0,
          moviePercentage: 0,
          seriesPercentage: 0,
          shortPercentage: 0,
          musicPercentage: 0,
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Latest Assigned Percentage',
            style: TextStyle(
              color: theme.canvasColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _metricTile(
                theme,
                'Level',
                percentage.level.isEmpty ? level : percentage.level,
                Icons.badge_outlined,
              ),
              _metricTile(theme, 'Movie', _percent(percentage.moviePercentage),
                  Icons.movie_outlined),
              _metricTile(theme, 'Series',
                  _percent(percentage.seriesPercentage), Icons.live_tv),
              _metricTile(
                theme,
                'Short',
                _percent(percentage.shortPercentage),
                Icons.play_circle_outline,
              ),
              _metricTile(theme, 'Music', _percent(percentage.musicPercentage),
                  Icons.music_note_outlined),
              if (percentage.viewsPercentage > 0)
                _metricTile(theme, 'Views',
                    _percent(percentage.viewsPercentage),
                    Icons.visibility_outlined),
              if (percentage.newUserPercentage > 0)
                _metricTile(theme, 'New User',
                    _percent(percentage.newUserPercentage),
                    Icons.person_add_alt),
              if (percentage.shortPurchasePercentage > 0)
                _metricTile(theme, 'Short Purchase',
                    _percent(percentage.shortPurchasePercentage),
                    Icons.shopping_bag_outlined),
              _metricTile(theme, 'Date', _date(percentage.createdDate),
                  Icons.calendar_month_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
  ) {
    final width = ResponsiveWidget.isMobile(context)
        ? (MediaQuery.of(context).size.width - 46) / 2
        : 210.0;

    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.primaryColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: theme.canvasColor.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.canvasColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(ThemeData theme, List<PromoterPercentage> history) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Percentage History',
            style: TextStyle(
              color: theme.canvasColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (history.isEmpty)
            Text(
              'No percentage history available.',
              style: TextStyle(color: theme.canvasColor.withValues(alpha: 0.7)),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStatePropertyAll(
                  theme.primaryColor.withValues(alpha: 0.12),
                ),
                columns: const [
                  DataColumn(label: Text('Level')),
                  DataColumn(label: Text('Movie %')),
                  DataColumn(label: Text('Series %')),
                  DataColumn(label: Text('Short %')),
                  DataColumn(label: Text('Music %')),
                  DataColumn(label: Text('Date')),
                ],
                rows: history.map((item) {
                  return DataRow(
                    cells: [
                      DataCell(Text(item.level)),
                      DataCell(Text(_percent(item.moviePercentage))),
                      DataCell(Text(_percent(item.seriesPercentage))),
                      DataCell(Text(_percent(item.shortPercentage))),
                      DataCell(Text(_percent(item.musicPercentage))),
                      DataCell(Text(_date(item.createdDate))),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  String _percent(num value) {
    final text = value % 1 == 0 ? value.toInt().toString() : value.toString();
    return '$text%';
  }

  String _date(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy').format(date);
  }
}
