import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/request/save_promoter_request.dart';
import 'package:promoter_ott/data/models/response/reportingPromoterResponse.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:provider/provider.dart';

class AddPromoterDialog extends StatefulWidget {
  final void Function(SavePromoterRequest) onAdd;
  final String selectedPromoterLevel;

  const AddPromoterDialog({
    required this.onAdd,
    required this.selectedPromoterLevel,
    super.key,
  });

  @override
  _AddPromoterDialogState createState() => _AddPromoterDialogState();
}

class _AddPromoterDialogState extends State<AddPromoterDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController promoterNameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController talukaController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();

  List<String> levels = [];
  String selectedLevel = '';
  User? _selectedUser;
  PromotersList? _selectedPromoters;

  @override
  void initState() {
    super.initState();
    _initLevels();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || selectedLevel.isEmpty) return;
      final provider = context.read<PromoterProvider>();
      debugPrint(
          'AddPromoterDialog: initial getReportingPromoters level=$selectedLevel location=""');
      provider.getReportingPromoters(selectedLevel, '');
    });
    _getUserData();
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

  Future<void> _getUserData() async {
    final provider = Provider.of<PromoterProvider>(context, listen: false);
    await provider.fetchUsers();
    if (provider.users.isNotEmpty) {
      setState(() {
        _selectedUser = provider.users.first;
      });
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
                const SizedBox(height: 16),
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
                    hintText: 'State',
                    textInputType: TextInputType.name,
                    onValueChange: (value) {
                      if (selectedLevel != 'State') {
                        provider.getReportingPromoters('State', value);
                      }
                    },
                  ),
                if (['District', 'Taluka'].contains(selectedLevel) &&
                    (widget.selectedPromoterLevel == 'State' ||
                        widget.selectedPromoterLevel == 'National'))
                  CustomTextField(
                    controller: districtController,
                    hintText: 'District',
                    textInputType: TextInputType.name,
                    onValueChange: (value) {
                      if (selectedLevel == 'Taluka') {
                        provider.getReportingPromoters('District', value);
                      }
                    },
                  ),
                if (selectedLevel == 'Taluka')
                  CustomTextField(
                    controller: talukaController,
                    hintText: 'Taluka',
                    textInputType: TextInputType.name,
                  ),
                _buildUserDropdownField(theme, provider.users),
                CustomTextField(
                  controller: contactController,
                  hintText: 'Contact',
                  textInputType: TextInputType.number,
                ),
                CustomTextField(
                  controller: emailController,
                  hintText: 'Email',
                  textInputType: TextInputType.emailAddress,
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
            child: Text(
              'Cancel',
              style: TextStyle(color: theme.canvasColor),
            ),
          ),
          GestureDetector(
            onTap: () async {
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
                    _selectedUser == null ||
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
                    _selectedUser == null ||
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
                    _selectedUser == null ||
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
                    _selectedUser == null ||
                    _selectedPromoters == null) {
                  CustomToast.show(
                      context,
                      isSuccess: false,
                      'Please fill in all required fields.');
                  return;
                }
              }

              widget.onAdd(
                SavePromoterRequest(
                  id: 0,
                  area: cityController.text,
                  access: '',
                  city: cityController.text,
                  district: districtController.text,
                  createdDate: DateTime.now().toString().split(' ')[0],
                  country: countryController.text,
                  level: selectedLevel,
                  pincode: pincodeController.text,
                  promoterName: nameController.text,
                  role: "PROMOTER",
                  state: stateController.text,
                  promoterId: _selectedPromoters?.id ?? 0,
                  taluka: talukaController.text,
                  userId: _selectedUser?.id ?? 0,
                ),
              );
              CustomToast.show(
                  context, isSuccess: true, 'Promoter added successfully.');

              Navigator.pop(context);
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
        if (value == null) return;
        debugPrint(
            'AddPromoterDialog: selected level=$value, calling getReportingPromoters');
        setState(() {
          selectedLevel = value;
          _selectedPromoters = null;
        });
        provider.getReportingPromoters(value, '');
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

  Widget _buildUserDropdownField(ThemeData theme, List<User> users) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        DropdownButtonFormField<User>(
          value: _selectedUser,
          items: users.map((user) {
            return DropdownMenuItem<User>(
              value: user,
              child: Row(
                children: [
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      foregroundImage: NetworkImage(user.profilePhoto ?? ''),
                      backgroundColor: theme.scaffoldBackgroundColor,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${user.firstName ?? ''} ${user.lastName ?? ''}",
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        "${user.mobileNumber ?? ''} | ${user.emailId ?? ''}",
                        style: TextStyle(
                          color: theme.canvasColor.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
          selectedItemBuilder: (BuildContext context) {
            return users.map((user) {
              return Text(
                "${user.firstName ?? ''} ${user.lastName ?? ''}",
                style: theme.textTheme.bodyMedium,
              );
            }).toList();
          },
          onChanged: (user) {
            if (user != null) {
              setState(
                () {
                  _selectedUser = user;
                  nameController.text =
                      "${user.firstName ?? ''} ${user.lastName ?? ''}";
                  emailController.text = user.emailId ?? '';
                  contactController.text = user.mobileNumber ?? '';
                },
              );
            }
          },
          decoration: InputDecoration(
            labelText: 'Select User',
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
          hint: Text("Select a user", style: theme.textTheme.bodySmall),
        ),
        const SizedBox(height: 16),
      ],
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
                promoterNameController.text = promoter.promoterName ?? '';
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
void showAddPromoterDialog(
  BuildContext context,
  void Function(SavePromoterRequest) onAdd,
) {
  final currentLevel =
      Provider.of<PromoterProvider>(context, listen: false).getCurrentLevel();
  showDialog(
    context: context,
    builder: (context) => AddPromoterDialog(
      onAdd: onAdd,
      selectedPromoterLevel: currentLevel,
    ),
  );
}
