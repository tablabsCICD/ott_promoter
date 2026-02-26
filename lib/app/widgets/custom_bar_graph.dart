import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';

class CustomBarGraph extends StatefulWidget {
  final String title;
  final String yAxisLabel;
  final List<Map<String, dynamic>> graphData;
  final List<String> metrics;
  final bool isWeek;
  final bool isMonth;
  final bool isYear;
  final Function({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  })? onRangeSelected;

  const CustomBarGraph({
    super.key,
    required this.title,
    required this.yAxisLabel,
    required this.graphData,
    required this.metrics,
    required this.isWeek,
    required this.isMonth,
    required this.isYear,
    this.onRangeSelected,
  });

  @override
  State<CustomBarGraph> createState() => _CustomBarGraphState();
}

class _CustomBarGraphState extends State<CustomBarGraph> {
  DateTimeRange? selectedDateRange;
  DateTime get today => DateTime.now();
  String activeButton = 'W';

  @override
  void initState() {
    super.initState();
    activeButton = _activeRangeFromWidget();
  }

  @override
  void didUpdateWidget(covariant CustomBarGraph oldWidget) {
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

    return Card(
      color: selectedThemeData.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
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
      ),
    );
  }

  Widget _buildTitle(ThemeData selectedThemeData) {
    return Text(
      widget.title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: selectedThemeData.primaryColor,
      ),
    );
  }

  Widget _buildDateSelection() {
    String rangeText = 'Select Date Range';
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
    final List<Color> barColors = [
      const Color(0xFFB00710), // Darker
      const Color(0xFFE50914), // Base
      const Color(0xFFFF5A60), // Lighter
    ];

    return SfCartesianChart(
      primaryXAxis: CategoryAxis(),
      legend: Legend(isVisible: widget.metrics.length > 1),
      tooltipBehavior: TooltipBehavior(enable: true),
      primaryYAxis: NumericAxis(title: AxisTitle(text: widget.yAxisLabel)),
      series: widget.metrics.asMap().entries.map((entry) {
        final int index = entry.key;
        final String metric = entry.value;

        return ColumnSeries<Map<String, dynamic>, String>(
          name: metric,
          dataSource:
              widget.graphData.where((e) => e.containsKey(metric)).toList(),
          xValueMapper: (data, _) => data["date"].toString(),
          yValueMapper: (data, _) => data[metric],
          dataLabelSettings: const DataLabelSettings(isVisible: true),
          color: barColors[index % barColors.length], // Cycle through shades
        );
      }).toList(),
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
