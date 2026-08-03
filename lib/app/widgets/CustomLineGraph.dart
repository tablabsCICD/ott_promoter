import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CustomLineGraph extends StatefulWidget {
  final String title;
  final String yAxisLabel;
  final List<Map<String, dynamic>> graphData;
  final List<String> metrics;
  final bool isWeek;
  final bool isMonth;
  final bool isYear;
  final bool showTotal;
  final bool isLoading;
  final Function({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  })? onRangeSelected;

  const CustomLineGraph({
    super.key,
    required this.title,
    required this.yAxisLabel,
    required this.graphData,
    required this.metrics,
    required this.isWeek,
    required this.isMonth,
    required this.isYear,
    this.isLoading = false,
    this.showTotal = false,
    this.onRangeSelected,
  });

  @override
  State<CustomLineGraph> createState() => _CustomLineGraphState();
}

class _CustomLineGraphState extends State<CustomLineGraph> {
  DateTimeRange? selectedDateRange;
  DateTime get today => DateTime.now();
  String activeButton = 'W';

  @override
  void initState() {
    super.initState();
    activeButton = _activeRangeFromWidget();
  }

  @override
  void didUpdateWidget(covariant CustomLineGraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (selectedDateRange == null &&
        (oldWidget.isWeek != widget.isWeek ||
            oldWidget.isMonth != widget.isMonth ||
            oldWidget.isYear != widget.isYear)) {
      activeButton = _activeRangeFromWidget();
    }
  }

  Future<void> _pickDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (!mounted) return;
    if (picked != null) {
      setState(() {
        selectedDateRange = picked;
        activeButton = 'Custom Dates';
      });
      widget.onRangeSelected?.call(
        range: 'Custom Dates',
        startDate: picked.start,
        endDate: picked.end,
      );
    }
  }

  void _setDateRange(String label) {
    setState(() {
      activeButton = label;
      selectedDateRange = null;
    });
    widget.onRangeSelected?.call(range: label);
  }

  @override
  Widget build(BuildContext context) {
    final selectedThemeData =
        Provider.of<ThemeProvider>(context, listen: true).getTheme;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          _buildTitle(selectedThemeData),
          const SizedBox(height: 10),
          _buildDateSelection(),
          const SizedBox(height: 10),
          Expanded(child: _buildChart(selectedThemeData)),
          const SizedBox(height: 10),
          _buildFilterOptions(selectedThemeData),
        ],
      ),
    );
  }

  Widget _buildTitle(ThemeData selectedThemeData) {
    double total = 0;

    if (widget.showTotal && widget.graphData.isNotEmpty) {
      final metric =
          widget.metrics.first; // Use first metric to calculate total
      total = widget.graphData
          .map((data) => (data[metric] ?? 0).toDouble())
          .fold(0, (prev, curr) => prev + curr);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: selectedThemeData.primaryColor,
          ),
        ),
        if (widget.showTotal)
          Text(
            "( Total: $total )", // Or use NumberFormat if needed
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: selectedThemeData.canvasColor,
            ),
          ),
      ],
    );
  }

  Widget _buildDateSelection() {
    String rangeText = '';
    if (selectedDateRange != null) {
      rangeText =
          "${DateFormat.yMMMd().format(selectedDateRange!.start)} - ${DateFormat.yMMMd().format(selectedDateRange!.end)}";
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          rangeText,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildChart(ThemeData selectedThemeData) {
    return Stack(
      children: [
        SfCartesianChart(
          primaryXAxis: CategoryAxis(),
          legend: Legend(isVisible: widget.metrics.length > 1),
          tooltipBehavior: TooltipBehavior(enable: true),
          series: widget.metrics.map((metric) {
            return LineSeries<Map<String, dynamic>, String>(
              name: metric,
              // Syncfusion's fade transition can attempt to refresh its render
              // object while this chart is being unmounted on Flutter web.
              animationDuration: 0,
              dataSource:
                  widget.graphData.where((e) => e.containsKey(metric)).toList(),
              xValueMapper: (data, _) => data["label"].toString(),
              yValueMapper: (data, _) => data[metric],
              dataLabelSettings: const DataLabelSettings(isVisible: true),
              color: selectedThemeData.primaryColor,
              markerSettings: const MarkerSettings(isVisible: true),
            );
          }).toList(),
        ),
        // if (widget.isLoading)
        //   Positioned.fill(
        //     child: Container(
        //       color: selectedThemeData.scaffoldBackgroundColor.withValues(
        //         alpha: 0.15,
        //       ),
        //       child: Center(
        //         child: CircularProgressIndicator(
        //           color: selectedThemeData.primaryColor,
        //         ),
        //       ),
        //     ),
        //   ),
      ],
    );
  }

  Widget _buildFilterOptions(ThemeData selectedThemeData) {
    final filterOptions = ['W', 'M', 'Y'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ...filterOptions.map(
          (label) => _buildFilterButton(label, selectedThemeData),
        ),
        _buildFilterButton('Custom Dates', selectedThemeData, isCustom: true),
      ],
    );
  }

  Widget _buildFilterButton(String label, ThemeData selectedThemeData,
      {bool isCustom = false}) {
    final bool isActive = activeButton == label;
    return InkWell(
      onTap: isCustom ? _pickDateRange : () => _setDateRange(label),
      child: Container(
        decoration: BoxDecoration(
          color: isActive
              ? selectedThemeData.primaryColor
              : selectedThemeData.cardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? selectedThemeData.primaryColor : Colors.grey,
            width: 0.4,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        child: Text(
          ResponsiveWidget.isMobile(context)
              ? label
              : label == 'W'
                  ? 'Week'
                  : label == 'M'
                      ? 'Month'
                      : label == 'Y'
                          ? 'Year'
                          : label,
          style: TextStyle(
            color: isActive ? Colors.white : selectedThemeData.canvasColor,
          ),
        ),
      ),
    );
  }

  String _activeRangeFromWidget() {
    if (widget.isMonth) return 'M';
    if (widget.isYear) return 'Y';
    return 'W';
  }
}
