import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/count_dashboard_provider.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:provider/provider.dart';

class LocationFilterWidget extends StatefulWidget {
  const LocationFilterWidget({super.key});

  @override
  State<LocationFilterWidget> createState() => _LocationFilterWidgetState();
}

class _LocationFilterWidgetState extends State<LocationFilterWidget> {
  Future<void> _applyFilters(Map<String, String?> values) async {
    final provider = context.read<LocationFilterProvider>();
    await provider.setFilters(
      country: values['country'],
      state: values['state'],
      district: values['district'],
      taluka: values['taluka'],
    );

    if (!mounted) return;
    await context
        .read<CountDashboardProvider>()
        .getDashboardData(locationFilterProvider: provider);
    if (!mounted) return;
    CustomToast.show(context, 'Location filters applied.', isSuccess: true);
  }

  Future<void> _clearFilters() async {
    final provider = context.read<LocationFilterProvider>();
    await provider.clearFilters();
    if (!mounted) return;
    await context
        .read<CountDashboardProvider>()
        .getDashboardData(locationFilterProvider: provider);
    if (!mounted) return;
    CustomToast.show(context, 'Location filters cleared.', isSuccess: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationFilterProvider>();
    final theme = context.watch<ThemeProvider>().getTheme;

    final selectedItems = <_FilterPillData>[
      if (provider.country != null)
        _FilterPillData(label: 'Country', value: provider.country!),
      if (provider.state != null)
        _FilterPillData(label: 'State', value: provider.state!),
      if (provider.district != null)
        _FilterPillData(label: 'District', value: provider.district!),
      if (provider.taluka != null)
        _FilterPillData(label: 'Taluka', value: provider.taluka!),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.canvasColor.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_outlined,
                  size: 18, color: theme.primaryColor),
              const SizedBox(width: 6),
              Text(
                'Location Filter',
                style: TextStyle(
                  color: theme.canvasColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (provider.hasAnyFilter)
                TextButton.icon(
                  onPressed: _clearFilters,
                  icon: Icon(Icons.clear, size: 16, color: theme.primaryColor),
                  label: Text(
                    'Clear',
                    style: TextStyle(color: theme.primaryColor),
                  ),
                ),
              FilledButton.icon(
                onPressed: () async {
                  final result = await showDialog<Map<String, String?>>(
                    context: context,
                    barrierDismissible: true,
                    builder: (_) => LocationFilterDialog(
                      initialCountry: provider.country,
                      initialState: provider.state,
                      initialDistrict: provider.district,
                      initialTaluka: provider.taluka,
                    ),
                  );

                  if (result != null) {
                    await _applyFilters(result);
                  }
                },
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('Change'),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 36),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (selectedItems.isEmpty)
            Text(
              'Showing data for all locations',
              style: TextStyle(
                fontSize: 12,
                color: theme.canvasColor.withValues(alpha: 0.7),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: selectedItems
                  .map(
                    (item) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.primaryColor.withValues(alpha: 0.22),
                        ),
                      ),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${item.label}: ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: theme.primaryColor,
                              ),
                            ),
                            TextSpan(
                              text: item.value,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.canvasColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class LocationFilterDialog extends StatefulWidget {
  final String? initialCountry;
  final String? initialState;
  final String? initialDistrict;
  final String? initialTaluka;

  const LocationFilterDialog({
    super.key,
    this.initialCountry,
    this.initialState,
    this.initialDistrict,
    this.initialTaluka,
  });

  @override
  State<LocationFilterDialog> createState() => _LocationFilterDialogState();
}

class _LocationFilterDialogState extends State<LocationFilterDialog> {
  String? selectedCountry;
  String? selectedState;
  String? selectedDistrict;
  String? selectedTaluka;

  final Map<String, List<String>> countryStateMap = {
    'India': ['Maharashtra', 'Gujarat'],
    'USA': ['California', 'Texas'],
  };

  final Map<String, List<String>> stateDistrictMap = {
    'Maharashtra': ['Pune', 'Mumbai', 'Kolhapur'],
    'Gujarat': ['Ahmedabad', 'Surat'],
    'California': ['Los Angeles', 'San Francisco'],
    'Texas': ['Houston', 'Dallas'],
  };

  final Map<String, List<String>> districtTalukaMap = {
    'Pune': ['Haveli', 'Mulshi'],
    'Kolhapur': ['Kagal', 'Radhanagari', 'Panhala'],
    'Mumbai': ['Andheri', 'Borivali'],
    'Ahmedabad': ['Daskroi', 'Sanand'],
    'Surat': ['Choryasi', 'Kamrej'],
    'Los Angeles': ['Hollywood', 'Compton'],
    'San Francisco': ['Mission', 'Sunset'],
    'Houston': ['Downtown', 'Midtown'],
    'Dallas': ['Irving', 'Plano'],
  };

  @override
  void initState() {
    super.initState();
    selectedCountry = widget.initialCountry;
    selectedState = widget.initialState;
    selectedDistrict = widget.initialDistrict;
    selectedTaluka = widget.initialTaluka;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.canvasColor.withValues(alpha: 0.14)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.travel_explore,
                      color: theme.primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Choose Location',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: theme.canvasColor,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _selectedPathText(),
                style: TextStyle(
                  fontSize: 12,
                  color: theme.canvasColor.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 14),
              _buildDropdownCard(
                theme: theme,
                title: 'Country',
                icon: Icons.public,
                child: _buildDropdown(
                  value: selectedCountry,
                  items: countryStateMap.keys.toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCountry = value;
                      selectedState = null;
                      selectedDistrict = null;
                      selectedTaluka = null;
                    });
                  },
                ),
              ),
              _buildDropdownCard(
                theme: theme,
                title: 'State',
                icon: Icons.map,
                child: _buildDropdown(
                  value: selectedState,
                  items: selectedCountry != null
                      ? countryStateMap[selectedCountry] ?? []
                      : [],
                  onChanged: (value) {
                    setState(() {
                      selectedState = value;
                      selectedDistrict = null;
                      selectedTaluka = null;
                    });
                  },
                ),
              ),
              _buildDropdownCard(
                theme: theme,
                title: 'District',
                icon: Icons.location_city,
                child: _buildDropdown(
                  value: selectedDistrict,
                  items: selectedState != null
                      ? stateDistrictMap[selectedState] ?? []
                      : [],
                  onChanged: (value) {
                    setState(() {
                      selectedDistrict = value;
                      selectedTaluka = null;
                    });
                  },
                ),
              ),
              _buildDropdownCard(
                theme: theme,
                title: 'Taluka',
                icon: Icons.pin_drop,
                child: _buildDropdown(
                  value: selectedTaluka,
                  items: selectedDistrict != null
                      ? districtTalukaMap[selectedDistrict] ?? []
                      : [],
                  onChanged: (value) {
                    setState(() {
                      selectedTaluka = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          selectedCountry = null;
                          selectedState = null;
                          selectedDistrict = null;
                          selectedTaluka = null;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.primaryColor,
                        side: BorderSide(
                            color: theme.primaryColor.withValues(alpha: 0.35)),
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(context, {
                          'country': selectedCountry,
                          'state': selectedState,
                          'district': selectedDistrict,
                          'taluka': selectedTaluka,
                        });
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text(
                        'Apply Filters',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownCard({
    required ThemeData theme,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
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
              Icon(icon, size: 16, color: theme.primaryColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.canvasColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    final theme = Theme.of(context);
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: theme.cardColor,
      decoration: InputDecoration(
        fillColor: theme.cardColor,
        isDense: true,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: theme.primaryColor,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      ),
      hint: const Text('Select'),
      items: items
          .map((item) => DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              ))
          .toList(),
      onChanged: items.isEmpty ? null : onChanged,
    );
  }

  String _selectedPathText() {
    final values = [
      selectedCountry,
      selectedState,
      selectedDistrict,
      selectedTaluka
    ].where((e) => (e ?? '').trim().isNotEmpty).toList();

    if (values.isEmpty) return 'No location selected. Showing all data.';
    return 'Selected: ${values.join(' > ')}';
  }
}

class _FilterPillData {
  final String label;
  final String value;

  const _FilterPillData({required this.label, required this.value});
}
