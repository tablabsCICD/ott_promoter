import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/entity/location.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/data/models/request/save_promoter_request.dart';
import 'package:promoter_ott/data/models/response/reportingPromoterResponse.dart';
import 'package:provider/provider.dart';

class AddPromoterDialog extends StatefulWidget {
  final String selectedPromoterLevel;

  const AddPromoterDialog({
    super.key,
    required this.onAdd,
    required this.selectedPromoterLevel,
  });

  final void Function(SavePromoterRequest) onAdd;

  @override
  _AddPromoterDialogState createState() => _AddPromoterDialogState();
}

class _AddPromoterDialogState extends State<AddPromoterDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController talukaController = TextEditingController();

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
      provider.getReportingPromoters(selectedLevel, '');
    });
    _getUserData();
  }

  void _initLevels() {
    if (widget.selectedPromoterLevel == 'National') {
      levels = ['State', 'District', 'Taluka', 'Influencer'];
      selectedLevel = 'State';
    } else if (widget.selectedPromoterLevel == 'State') {
      levels = ['District', 'Taluka', 'Influencer'];
      selectedLevel = 'District';
    } else if (widget.selectedPromoterLevel == 'District') {
      levels = ['Taluka', 'Influencer'];
      selectedLevel = 'Taluka';
    } else {
      levels = ['Influencer'];
      selectedLevel = 'Influencer';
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
        title: const Text(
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
                if (selectedLevel != 'Influencer') ...[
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
                ],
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
                    ? const SizedBox()
                    : (widget.selectedPromoterLevel == "State" &&
                            selectedLevel == 'District')
                        ? const SizedBox()
                        : (widget.selectedPromoterLevel == "District" &&
                                selectedLevel == 'Taluka')
                            ? const SizedBox()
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
              if (selectedLevel != 'Influencer') {
                if (widget.selectedPromoterLevel == 'National') {
                  countryController.text =
                      currentMainPromoter?.location?.country ?? '';
                } else if (widget.selectedPromoterLevel == 'State') {
                  countryController.text =
                      currentMainPromoter?.location?.country ?? '';
                  stateController.text =
                      currentMainPromoter?.location?.state ?? '';
                } else if (widget.selectedPromoterLevel == 'District') {
                  countryController.text =
                      currentMainPromoter?.location?.country ?? '';
                  stateController.text =
                      currentMainPromoter?.location?.state ?? '';
                  districtController.text =
                      currentMainPromoter?.location?.district ?? '';
                } else {
                  countryController.text =
                      currentMainPromoter?.location?.country ?? '';
                }
              }

              if (_selectedPromoters == null) {
                _selectedPromoters = PromotersList(
                    id: currentMainPromoter?.id,
                    promoterName: currentMainPromoter?.promoterName,
                    level: currentMainPromoter?.level);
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
                // Influencer or other level: address is optional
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
                  access: '',
                  createdDate: DateTime.now().toString().split(' ')[0],
                  area: selectedLevel == 'Influencer'
                      ? ''
                      : talukaController.text,
                  city: selectedLevel == 'Influencer'
                      ? ''
                      : talukaController.text,
                  country: selectedLevel == 'Influencer'
                      ? ''
                      : countryController.text,
                  district: selectedLevel == 'Influencer'
                      ? ''
                      : districtController.text,
                  pincode: '',
                  state:
                      selectedLevel == 'Influencer' ? '' : stateController.text,
                  taluka: selectedLevel == 'Influencer'
                      ? ''
                      : talukaController.text,
                  level: selectedLevel,
                  promoterId:
                      _selectedPromoters?.id ?? currentMainPromoter?.id ?? 0,
                  promoterName: nameController.text,
                  role:
                      selectedLevel == 'Influencer' ? 'Influencer' : "PROMOTER",
                  userId: _selectedUser?.id ?? 0,
                ),
              );

              Navigator.pop(context);
            },
            child: Container(
              height: 40,
              width: 100,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildLevelDropdown(ThemeData theme, PromoterProvider provider) {
    final String? effectiveLevel = levels.contains(selectedLevel)
        ? selectedLevel
        : (levels.isNotEmpty ? levels.first : null);

    return DropdownButtonFormField<String>(
      value: effectiveLevel,
      dropdownColor: theme.cardColor,
      decoration: InputDecoration(
        labelText: 'Select Promoter Level',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      items: levels.map((String level) {
        return DropdownMenuItem<String>(
          value: level,
          child: Text(level),
        );
      }).toList(),
      onChanged: (String? newValue) {
        if (newValue == null) return;
        setState(() {
          selectedLevel = newValue;
          _selectedPromoters = null;
        });

        String searchLocation = '';
        if (selectedLevel == 'State') {
          searchLocation = stateController.text;
        } else if (selectedLevel == 'District') {
          searchLocation = districtController.text;
        }

        provider.getReportingPromoters(selectedLevel, searchLocation);
      },
    );
  }

  Widget _buildUserDropdownField(ThemeData theme, List<User> user) {
    final User? effectiveUser = user.contains(_selectedUser)
        ? _selectedUser
        : (user.isNotEmpty ? user.first : null);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border.all(color: Colors.grey, width: 1.0),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<User>(
          value: effectiveUser,
          isExpanded: true,
          hint: const Text("Select User"),
          items: user.map((User item) {
            return DropdownMenuItem<User>(
              value: item,
              child: Text(
                "${item.firstName ?? ''} ${item.lastName ?? ''} (${item.refferCode ?? ''})",
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (User? newValue) {
            if (newValue == null) return;
            setState(() {
              _selectedUser = newValue;
              nameController.text =
                  "${newValue.firstName ?? ''} ${newValue.lastName ?? ''}"
                      .trim();
              contactController.text = newValue.mobileNumber ?? '';
              emailController.text = newValue.emailId ?? '';
            });
          },
        ),
      ),
    );
  }

  Widget _buildPromoterDropdownField(ThemeData theme,
      List<PromotersList> promotersList, PromoterProvider provider) {
    final PromotersList? effectivePromoter =
        promotersList.contains(_selectedPromoters) ? _selectedPromoters : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border.all(color: Colors.grey, width: 1.0),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<PromotersList>(
          value: effectivePromoter,
          isExpanded: true,
          hint: Text(
            promotersList.isEmpty
                ? "No Reporting Promoters Found"
                : "Select Reporting Promoter",
          ),
          items: promotersList.map((PromotersList item) {
            return DropdownMenuItem<PromotersList>(
              value: item,
              child: Text(
                item.promoterName ?? '',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (PromotersList? newValue) {
            setState(() {
              _selectedPromoters = newValue;
            });
          },
        ),
      ),
    );
  }
}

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
