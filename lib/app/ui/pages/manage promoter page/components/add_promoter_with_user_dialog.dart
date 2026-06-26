import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/request/save_promoter_with_user_request.dart';
import 'package:promoter_ott/data/models/response/reportingPromoterResponse.dart';
import 'package:provider/provider.dart';

class AddPromoterWithUserDialog extends StatefulWidget {
  final Future<Map<String, dynamic>> Function(SavePromoterWithUserRequest)
      onAdd;
  final String selectedPromoterLevel;

  const AddPromoterWithUserDialog({
    required this.onAdd,
    required this.selectedPromoterLevel,
    super.key,
  });

  @override
  _AddPromoterWithUserDialogState createState() =>
      _AddPromoterWithUserDialogState();
}

class _AddPromoterWithUserDialogState extends State<AddPromoterWithUserDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController talukaController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController createdDateController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController roleController = TextEditingController();

  List<String> levels = [];
  String selectedLevel = '';
  PromotersList? _selectedPromoters;

  @override
  void initState() {
    super.initState();
    _initLevels();
  }

  void _initLevels() {
    if (widget.selectedPromoterLevel == 'National') {
      levels = ['State', 'District', 'Taluka'];
      selectedLevel = 'State';
    } else if (widget.selectedPromoterLevel == 'State') {
      levels = ['District', 'Taluka'];
      selectedLevel = 'District';
    } else {
      levels = ['Taluka'];
      selectedLevel = 'Taluka';
    }
    setState(() {});
  }

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() => dateOfBirthController.text =
          pickedDate.toLocal().toString().split(' ')[0]);
      //userProvider.setDate(pickedDate, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    return Consumer<PromoterProvider>(builder: (context, provider, child) {
      return AlertDialog(
        backgroundColor: theme.cardColor,
        title: Text(
          'Add New Promoter',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: SizedBox(
          width: 600,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLevelDropdown(theme, provider),
                CustomTextField(
                  controller: nameController,
                  hintText: 'Enter Full Name',
                  label: 'Name',
                  textInputType: TextInputType.name,
                ),
                CustomTextField(
                  controller: contactController,
                  label: 'Contact',
                  hintText: '9XXXXXXXX0',
                  textInputType: TextInputType.number,
                ),
                CustomTextField(
                  controller: emailController,
                  label: 'Email',
                  hintText: 'john@example.com',
                  textInputType: TextInputType.emailAddress,
                ),
                SizedBox(height: 10),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Birth Date",
                        style: TextStyle(
                            color: theme.canvasColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w500))),
                SizedBox(height: 5),
                TextFormField(
                  cursorColor: const Color(0xFFE50914),
                  controller: dateOfBirthController,
                  readOnly: true,
                  onTap: () {
                    _selectDate();
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: theme.cardColor,
                    hintText: "Enter Birth Date",
                    hintStyle: TextStyle(
                      color: theme.canvasColor,
                      fontSize: 13,
                    ),
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: theme.primaryColor,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                // /const SizedBox(height: 16),
                // CustomTextField(
                //   controller: countryController,
                //   hintText: 'Country',
                //   textInputType: TextInputType.name,
                //   onValueChange: (value) {
                //     provider.getReportingPromoters(selectedLevel, value);
                //   },
                // ),
                if (['State', 'District', 'Taluka'].contains(selectedLevel) &&
                    widget.selectedPromoterLevel == 'National')
                  CustomTextField(
                    controller: stateController,
                    label: 'State',
                    hintText: 'Enter State Name',
                    textInputType: TextInputType.name,
                    onValueChange: (value) {
                      if (selectedLevel != 'State') {
                        provider.getReportingPromoters('State', value);
                      }
                    },
                  ),
                if (['State', 'District', 'Taluka'].contains(selectedLevel) &&
                        (widget.selectedPromoterLevel == 'National') ||
                    (widget.selectedPromoterLevel == 'State'))
                  CustomTextField(
                    controller: districtController,
                    label: 'District',
                    hintText: 'Enter District Name',
                    textInputType: TextInputType.name,
                    onValueChange: (value) {
                      if (selectedLevel == 'Taluka') {
                        provider.getReportingPromoters('District', value);
                      }
                    },
                  ),
                CustomTextField(
                  controller: talukaController,
                  label: 'Taluka',
                  hintText: 'Enter Taluka Name',
                  textInputType: TextInputType.name,
                ),

                (widget.selectedPromoterLevel == "National" &&
                        selectedLevel == 'State')
                    ? SizedBox()
                    : (widget.selectedPromoterLevel == "State" &&
                            selectedLevel == 'District')
                        ? SizedBox()
                        : (widget.selectedPromoterLevel == "District" &&
                                selectedLevel == 'Taluka')
                            ? SizedBox()
                            : _buildPromoterDropdownField(
                                theme,
                                provider.reportingPromoters,
                                provider,
                              ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          GestureDetector(
            onTap: () async {
              var userProvider =
                  Provider.of<UserProvider>(context, listen: false);
              //log("======= ======= ${userProvider.userObject.refferCode}");
              PromoterObject? currentMainPromoter = await LocalSharePreferences
                  .localSharePreferences
                  .getPromoter();
              if (widget.selectedPromoterLevel == 'National') {
                countryController.text =
                    currentMainPromoter!.location!.country!;
              } else if (widget.selectedPromoterLevel == 'State') {
                countryController.text =
                    currentMainPromoter!.location!.country!;
                stateController.text = currentMainPromoter.location!.state!;
              } else if (widget.selectedPromoterLevel == 'District') {
                countryController.text =
                    currentMainPromoter!.location!.country!;
                stateController.text = currentMainPromoter.location!.state!;
                districtController.text =
                    currentMainPromoter.location!.district!;
              } else {
                countryController.text =
                    currentMainPromoter!.location!.country!;
              }

              if (_selectedPromoters == null ?? true) {
                _selectedPromoters = PromotersList(
                    id: currentMainPromoter!.id,
                    promoterName: currentMainPromoter.promoterName,
                    level: currentMainPromoter.level);
              }
              if (selectedLevel == 'State') {
                if (nameController.text.isEmpty ||
                    stateController.text.isEmpty ||
                    selectedLevel.isEmpty ||
                    _selectedPromoters == null) {
                  CustomToast.show(
                      context,
                      isSuccess: false,
                      'Please fill in all required fields.');
                  return;
                }
              } else if (selectedLevel == 'District') {
                if (nameController.text.isEmpty ||
                    stateController.text.isEmpty ||
                    districtController.text.isEmpty ||
                    selectedLevel.isEmpty ||
                    _selectedPromoters == null) {
                  CustomToast.show(
                      context,
                      isSuccess: false,
                      'Please fill in all required fields.');
                  return;
                }
              } else if (selectedLevel == 'Taluka') {
                if (nameController.text.isEmpty ||
                    stateController.text.isEmpty ||
                    districtController.text.isEmpty ||
                    talukaController.text.isEmpty ||
                    selectedLevel.isEmpty ||
                    _selectedPromoters == null) {
                  CustomToast.show(
                      context,
                      isSuccess: false,
                      'Please fill in all required fields.');
                  return;
                }
              } else {
                if (nameController.text.isEmpty ||
                    selectedLevel.isEmpty ||
                    _selectedPromoters == null) {
                  CustomToast.show(
                      context,
                      isSuccess: false,
                      'Please fill in all required fields.');
                  return;
                }
              }

              final fullName = nameController.text.trim();
              final nameParts =
                  fullName.split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
              final firstName = nameParts.isEmpty ? fullName : nameParts.first;
              final lastName = nameParts.length <= 1
                  ? ''
                  : nameParts.skip(1).join(' ');
              final referralCode =
                  currentMainPromoter?.userId?.refferCode?.trim().isNotEmpty ==
                          true
                      ? currentMainPromoter!.userId!.refferCode
                      : userProvider.userObject.refferCode;

              final result = await widget.onAdd(
                SavePromoterWithUserRequest(
                  access: '',
                  promoterId:
                      _selectedPromoters?.id ?? currentMainPromoter?.id ?? 0,
                  promoterName: fullName,
                  firstName: firstName,
                  lastName: lastName,
                  emailId: emailController.text.trim(),
                  mobileNumber: contactController.text.trim(),
                  area: cityController.text.trim(),
                  city: cityController.text.trim(),
                  taluka: talukaController.text.trim(),
                  district: districtController.text.trim(),
                  state: stateController.text.trim(),
                  country: countryController.text.trim(),
                  pincode: '',
                  createdDate: DateTime.now().toString().split(' ')[0],
                  dob: dateOfBirthController.text.trim(),
                  level: selectedLevel,
                  role: "PROMOTER",
                  addressProof: '',
                  identityProof: '',
                  bankProof: '',
                  bankAccountNumber: '',
                  bankIfscNumber: '',
                  refferedBy: referralCode,
                ),
              );

              final bool success = result['success'] == true;
              final String message =
                  (result['message'] ?? 'Failed to add promoter').toString();
              CustomToast.show(context, isSuccess: success, message);
              if (success) {
                Navigator.pop(context);
              }
            },
            child: Container(
              height: 40,
              width: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: theme.primaryColor,
              ),
              child: const Center(
                child: Text(
                  'Add',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildLevelDropdown(ThemeData theme, PromoterProvider provider) {
    return DropdownButtonFormField<String>(
      value: selectedLevel,
      onChanged: (value) {
        provider.getReportingPromoters(value!, '');
        setState(() => selectedLevel = value);
      },
      decoration: InputDecoration(
        labelText: "Select Level",
        labelStyle: theme.textTheme.bodyMedium,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
        filled: true,
        fillColor: theme.cardColor,
      ),
      dropdownColor: theme.cardColor,
      items: levels
          .map((level) => DropdownMenuItem<String>(
                value: level,
                child: Text(level, style: theme.textTheme.bodyMedium),
              ))
          .toList(),
    );
  }

  Widget _buildPromoterDropdownField(
    ThemeData theme,
    List<PromotersList> promoters,
    PromoterProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        DropdownButtonFormField<PromotersList>(
          value: _selectedPromoters,
          items: promoters.map((promoter) {
            return DropdownMenuItem<PromotersList>(
              value: promoter,
              child: FutureBuilder<void>(
                future: provider.fetchPromoterById(promoter.id ?? 0),
                builder: (context, snapshot) {
                  final location = promoter.level == 'National'
                      ? provider.promoterByPromoterId?.location?.country ??
                          'Loading...'
                      : promoter.level == 'State'
                          ? provider.promoterByPromoterId?.location?.state ??
                              'Loading...'
                          : promoter.level == 'District'
                              ? provider.promoterByPromoterId?.location
                                      ?.district ??
                                  'Loading...'
                              : provider
                                      .promoterByPromoterId?.location?.taluka ??
                                  'Loading...';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promoter.promoterName ?? '',
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        "${promoter.level ?? 'NA'} Level | $location | ${promoter.id ?? ''}",
                        style: TextStyle(
                          color: theme.canvasColor.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          }).toList(),
          selectedItemBuilder: (BuildContext context) {
            return promoters.map((promoter) {
              return Text(
                promoter.promoterName ?? '',
                style: theme.textTheme.bodyMedium,
              );
            }).toList();
          },
          onChanged: (promoter) {
            if (promoter != null) {
              setState(() {
                _selectedPromoters = promoter;
                nameController.text = promoter.promoterName ?? '';
              });
            }
          },
          decoration: InputDecoration(
            labelText: 'Select Reporting Promoter',
            labelStyle: theme.textTheme.bodyMedium,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.primaryColor, width: 2),
            ),
          ),
          dropdownColor: theme.cardColor,
          hint: Text(
            "Select Reporting Promoter",
            style: theme.textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// Call this to show the dialog
void showAddPromoterWithUserDialog(
  BuildContext context,
  Future<Map<String, dynamic>> Function(SavePromoterWithUserRequest) onAdd,
) {
  final currentLevel =
      Provider.of<PromoterProvider>(context, listen: false).getCurrentLevel();
  showDialog(
    context: context,
    builder: (context) => AddPromoterWithUserDialog(
      onAdd: onAdd,
      selectedPromoterLevel: currentLevel,
    ),
  );
}
