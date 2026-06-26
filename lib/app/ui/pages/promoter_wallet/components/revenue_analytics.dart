import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/network/promoter_wallet_service.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/wallet_ui.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class RevenueAnalyticsSection extends StatelessWidget {
  final RevenueAnalytics? analytics; final bool isLoading; final String? error; final VoidCallback onRetry;
  const RevenueAnalyticsSection({super.key, required this.analytics, required this.isLoading, required this.error, required this.onRetry});
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (error != null) return walletSection(theme: theme, title: 'Revenue Analytics', child: walletError(theme: theme, message: error!, onRetry: onRetry));
    if (isLoading) return walletSection(theme: theme, title: 'Revenue Analytics', child: const SizedBox(height: 270, child: Center(child: CircularProgressIndicator())));
    if (analytics == null) return walletSection(theme: theme, title: 'Revenue Analytics', child: _empty(theme));
    return walletSection(theme: theme, title: 'Revenue Analytics', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Total revenue: ${walletCurrency.format(analytics!.totalRevenue)}', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 10),
      LayoutBuilder(builder: (_, box) { final chartWidth = box.maxWidth < 720 ? box.maxWidth : (box.maxWidth - 16) / 2; return Wrap(spacing: 16, runSpacing: 16, children: [
        SizedBox(width: chartWidth, height: 260, child: _line(theme)), SizedBox(width: chartWidth, height: 260, child: _bar(theme)), SizedBox(width: chartWidth, height: 260, child: _donut(theme)),
      ]); }),
    ]));
  }
  Widget _line(ThemeData theme) => _chartShell(theme, 'Monthly Revenue Trend', analytics!.monthlyRevenueTrend, SfCartesianChart(
    primaryXAxis: const CategoryAxis(), tooltipBehavior: TooltipBehavior(enable: true), series: <CartesianSeries<RevenuePoint, String>>[LineSeries<RevenuePoint, String>(dataSource: analytics!.monthlyRevenueTrend, xValueMapper: (p, _) => p.label, yValueMapper: (p, _) => p.revenue, color: theme.primaryColor, markerSettings: const MarkerSettings(isVisible: true))]));
  Widget _bar(ThemeData theme) => _chartShell(theme, 'Revenue by Subscription Plan', analytics!.revenueBySubscriptionPlan, SfCartesianChart(
    primaryXAxis: const CategoryAxis(labelRotation: -35), tooltipBehavior: TooltipBehavior(enable: true), series: <CartesianSeries<RevenuePoint, String>>[ColumnSeries<RevenuePoint, String>(dataSource: analytics!.revenueBySubscriptionPlan, xValueMapper: (p, _) => p.label, yValueMapper: (p, _) => p.revenue, color: theme.primaryColor)]));
  Widget _donut(ThemeData theme) => _chartShell(theme, 'Revenue by Status', analytics!.revenueByStatus, SfCircularChart(
    legend: const Legend(isVisible: true, overflowMode: LegendItemOverflowMode.wrap), tooltipBehavior: TooltipBehavior(enable: true), series: <CircularSeries<RevenuePoint, String>>[DoughnutSeries<RevenuePoint, String>(dataSource: analytics!.revenueByStatus, xValueMapper: (p, _) => p.label, yValueMapper: (p, _) => p.revenue, dataLabelSettings: const DataLabelSettings(isVisible: true))]));
  Widget _chartShell(ThemeData theme, String title, List<RevenuePoint> values, Widget chart) => Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(12)), child: values.isEmpty ? _empty(theme, title) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: theme.canvasColor)), Expanded(child: chart)]));
  Widget _empty(ThemeData theme, [String? title]) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.bar_chart_outlined, color: theme.canvasColor.withValues(alpha: .45), size: 32), const SizedBox(height: 6), Text(title == null ? 'No analytics available' : 'No data for $title', textAlign: TextAlign.center, style: TextStyle(color: theme.canvasColor.withValues(alpha: .7)))]));
}
