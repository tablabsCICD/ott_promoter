import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/count_dashboard_provider.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:provider/provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';

class LocationFilterWidget extends StatefulWidget {
  const LocationFilterWidget({super.key});

  @override
  State<LocationFilterWidget> createState() => _LocationFilterWidgetState();
}

class _LocationFilterWidgetState extends State<LocationFilterWidget> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocationFilterProvider>(context);
    final theme = Provider.of<ThemeProvider>(context).getTheme;

    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.canvasColor.withAlpha(80),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              //const SizedBox(width: 16),
              if (provider.country != null) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Country",
                      style: TextStyle(fontSize: 11, color: theme.primaryColor),
                    ),
                    Text(provider.country!),
                  ],
                ),
                const SizedBox(width: 8),
              ],
              if (provider.state != null) ...[
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                      border: Border.all(
                    color: theme.canvasColor.withAlpha(80),
                    width: 0.5,
                  )),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "State",
                      style: TextStyle(fontSize: 11, color: theme.primaryColor),
                    ),
                    Text(provider.state!),
                  ],
                ),
                const SizedBox(width: 8),
              ],
              if (provider.district != null) ...[
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                      border: Border.all(
                    color: theme.canvasColor.withAlpha(80),
                    width: 0.5,
                  )),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "District",
                      style: TextStyle(fontSize: 11, color: theme.primaryColor),
                    ),
                    Text(provider.district!),
                  ],
                ),
                const SizedBox(width: 8),
              ],
              if (provider.taluka != null) ...[
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                      border: Border.all(
                    color: theme.canvasColor.withAlpha(80),
                    width: 0.5,
                  )),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Taluka",
                      style: TextStyle(fontSize: 11, color: theme.primaryColor),
                    ),
                    Text(provider.taluka!),
                  ],
                ),
                const SizedBox(width: 8),
              ],
              //const SizedBox(width: 8),
            ],
          ),
        ),
        if (provider.hasAnyFilter)
          IconButton(
            onPressed: () async {
              await provider.clearFilters();
              Provider.of<CountDashboardProvider>(context, listen: false)
                  .getDashboardData(locationFilterProvider: provider);
            },
            icon: Icon(
              Icons.clear_sharp,
              color: theme.primaryColor,
            ),
          ),
        GestureDetector(
          onTap: () async {
            final result = await showGeneralDialog<Map<String, String?>>(
              context: context,
              barrierDismissible: true,
              barrierLabel: "Filter",
              pageBuilder: (context, animation, secondaryAnimation) {
                return LocationFilterDialog(
                  initialCountry: provider.country,
                  initialState: provider.state,
                  initialDistrict: provider.district,
                  initialTaluka: provider.taluka,
                );
              },
              transitionBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity:
                      CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  child: child,
                );
              },
            );

            if (result != null) {
              provider.setFilters(
                country: result['country'],
                state: result['state'],
                district: result['district'],
                taluka: result['taluka'],
              );
            }
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
              color: theme.primaryColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Center(
              child: Text(
                'Select Location',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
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

    final locationProvider =
        Provider.of<LocationFilterProvider>(context, listen: false);

    _loadDashboardData(locationProvider);
  }

  void _loadDashboardData(LocationFilterProvider provider) {
    Provider.of<CountDashboardProvider>(context, listen: false)
        .getDashboardData(locationFilterProvider: provider);
    //Provider.of<SettlementProvider>(context).fetchSettlementRecords();
  }

  @override
  Widget build(BuildContext context) {
    var selectedThemeData = Provider.of<ThemeProvider>(context).getTheme;
    final locationProvider =
        Provider.of<LocationFilterProvider>(context, listen: false);

    return Align(
      alignment: Alignment.topRight,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 400,
          margin: const EdgeInsets.only(top: 80, right: 24), // adjust top/right
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: selectedThemeData.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Select Location Filters",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.end,
                //   children: [
                //     TextButton(
                //         onPressed: () {},
                //         child: Text(
                //           'Clear',
                //           style: TextStyle(
                //             color: selectedThemeData.primaryColor,
                //           ),
                //         ))
                //   ],
                // ),
                _buildDropdown(
                  label: 'Country',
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
                  selectedThemeData: selectedThemeData,
                ),
                _buildDropdown(
                  label: 'State',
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
                  selectedThemeData: selectedThemeData,
                ),
                _buildDropdown(
                  label: 'District',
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
                  selectedThemeData: selectedThemeData,
                ),
                _buildDropdown(
                  label: 'Taluka',
                  value: selectedTaluka,
                  items: selectedDistrict != null
                      ? districtTalukaMap[selectedDistrict] ?? []
                      : [],
                  onChanged: (value) {
                    setState(() {
                      selectedTaluka = value;
                    });
                  },
                  selectedThemeData: selectedThemeData,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _loadDashboardData(locationProvider);
                        },
                        child: const Text(
                          "Cancel",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: selectedThemeData.primaryColor),
                        onPressed: () {
                          Navigator.pop(context, {
                            'country': selectedCountry,
                            'state': selectedState,
                            'district': selectedDistrict,
                            'taluka': selectedTaluka,
                          });
                          _loadDashboardData(locationProvider);
                        },
                        child: Text(
                          "Apply",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    required ThemeData selectedThemeData,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        dropdownColor: selectedThemeData.scaffoldBackgroundColor,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: 14, color: Colors.grey),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide:
                BorderSide(color: Colors.grey[400]!), // Default border color
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(
                color: Colors.grey[400]!), // Border color when enabled
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2), // Border color when focused
          ),
        ),
        value: value,
        items: items
            .map<DropdownMenuItem<String>>(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
