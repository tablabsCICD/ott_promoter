import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/services/location_service.dart';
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
    CustomToast.show(context, 'Location filters applied.', isSuccess: true);
  }

  Future<void> _clearFilters() async {
    final provider = context.read<LocationFilterProvider>();
    await provider.clearFilters();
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

  List<String> countries = [];
  List<String> states = [];
  List<String> districts = [];

  bool isLoadingCountries = false;
  bool isLoadingStates = false;
  bool isLoadingDistricts = false;

  @override
  void initState() {
    super.initState();
    selectedCountry = widget.initialCountry ?? 'India';
    selectedState = widget.initialState;
    selectedDistrict = widget.initialDistrict;
    selectedTaluka = widget.initialTaluka;

    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoadingCountries = true);
    final cList = await LocationService.instance.getCountries();
    if (!mounted) return;
    setState(() {
      countries = cList;
      isLoadingCountries = false;
    });

    if (selectedCountry != null) {
      await _loadStates(selectedCountry!);
    }
  }

  Future<void> _loadStates(String country) async {
    setState(() => isLoadingStates = true);
    final sList = await LocationService.instance.getStates(country);
    if (!mounted) return;
    setState(() {
      states = sList;
      isLoadingStates = false;
    });

    if (selectedState != null && states.contains(selectedState)) {
      await _loadDistricts(country, selectedState!);
    } else {
      setState(() {
        selectedState = null;
        districts = [];
      });
    }
  }

  Future<void> _loadDistricts(String country, String state) async {
    setState(() => isLoadingDistricts = true);
    final dList = await LocationService.instance.getDistricts(country, state);
    if (!mounted) return;
    setState(() {
      districts = dList;
      isLoadingDistricts = false;
      if (selectedDistrict != null && !districts.contains(selectedDistrict)) {
        selectedDistrict = null;
      }
    });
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
                isLoading: isLoadingCountries,
                child: _buildDropdown(
                  value: selectedCountry,
                  items: countries,
                  hintText: isLoadingCountries ? 'Loading countries...' : 'Select Country',
                  onChanged: (value) async {
                    if (value == selectedCountry) return;
                    setState(() {
                      selectedCountry = value;
                      selectedState = null;
                      selectedDistrict = null;
                      selectedTaluka = null;
                      states = [];
                      districts = [];
                    });
                    if (value != null) {
                      await _loadStates(value);
                    }
                  },
                ),
              ),
              _buildDropdownCard(
                theme: theme,
                title: 'State',
                icon: Icons.map,
                isLoading: isLoadingStates,
                child: _buildDropdown(
                  value: selectedState,
                  items: states,
                  hintText: isLoadingStates
                      ? 'Loading states...'
                      : selectedCountry == null
                          ? 'Select Country first'
                          : 'Select State',
                  onChanged: (value) async {
                    if (value == selectedState) return;
                    setState(() {
                      selectedState = value;
                      selectedDistrict = null;
                      selectedTaluka = null;
                      districts = [];
                    });
                    if (selectedCountry != null && value != null) {
                      await _loadDistricts(selectedCountry!, value);
                    }
                  },
                ),
              ),
              _buildDropdownCard(
                theme: theme,
                title: 'District',
                icon: Icons.location_city,
                isLoading: isLoadingDistricts,
                child: _buildDropdown(
                  value: selectedDistrict,
                  items: districts,
                  hintText: isLoadingDistricts
                      ? 'Loading districts...'
                      : selectedState == null
                          ? 'Select State first'
                          : 'Select District',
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
                title: 'Taluka / City',
                icon: Icons.pin_drop,
                child: TextFormField(
                  initialValue: selectedTaluka,
                  decoration: InputDecoration(
                    hintText: 'Enter Taluka or City',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (val) {
                    selectedTaluka = val.trim();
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
                          states = [];
                          districts = [];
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
    bool isLoading = false,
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
              if (isLoading) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.primaryColor,
                  ),
                ),
              ],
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
    String hintText = 'Select',
  }) {
    final theme = Theme.of(context);
    final validValue = (value != null && items.contains(value)) ? value : null;

    return DropdownButtonFormField<String>(
      initialValue: validValue,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      ),
      hint: Text(hintText),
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
