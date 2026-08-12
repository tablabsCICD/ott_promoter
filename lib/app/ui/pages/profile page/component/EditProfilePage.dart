import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/services/location_service.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/app/widgets/profile_image_widget.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, FocusNode> _focusNodes = {
    'firstName': FocusNode(),
    'lastName': FocusNode(),
    'email': FocusNode(),
    'mobile': FocusNode(),
    'city': FocusNode(),
  };

  List<String> countries = [];
  List<String> states = [];
  List<String> districts = [];

  bool isLoadingCountries = false;
  bool isLoadingStates = false;
  bool isLoadingDistricts = false;

  @override
  void dispose() {
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await getData();
      await _loadLocations();
    });
  }

  Future<void> getData() async {
    final localSharePreferences = LocalSharePreferences();
    final user = await localSharePreferences.getUser();
    final userId = user?.id;
    if (userId != null && mounted) {
      await Provider.of<UserProvider>(context, listen: false).getUserById(userId);
    }
  }

  Future<void> _loadLocations() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.countryController.text.trim().isEmpty) {
      userProvider.countryController.text = 'India';
    }

    setState(() => isLoadingCountries = true);
    final cList = await LocationService.instance.getCountries();
    if (!mounted) return;
    setState(() {
      countries = cList;
      isLoadingCountries = false;
    });

    final currentCountry = userProvider.countryController.text.trim();
    if (currentCountry.isNotEmpty) {
      await _loadStates(currentCountry);
    }
  }

  Future<void> _loadStates(String country) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    setState(() => isLoadingStates = true);
    final sList = await LocationService.instance.getStates(country);
    if (!mounted) return;
    setState(() {
      states = sList;
      isLoadingStates = false;
    });

    final currentState = userProvider.stateController.text.trim();
    if (currentState.isNotEmpty && states.contains(currentState)) {
      await _loadDistricts(country, currentState);
    }
  }

  Future<void> _loadDistricts(String country, String state) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    setState(() => isLoadingDistricts = true);
    final dList = await LocationService.instance.getDistricts(country, state);
    if (!mounted) return;
    setState(() {
      districts = dList;
      isLoadingDistricts = false;
    });

    final currentDistrict = userProvider.districtController.text.trim();
    if (currentDistrict.isNotEmpty && !districts.contains(currentDistrict)) {
      userProvider.districtController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);
    var selectedThemeData = themeProvider.getTheme;
    UserProvider userProvider = Provider.of<UserProvider>(context);

    final profilePhoto = userProvider.profileController.text.isNotEmpty
        ? userProvider.profileController.text
        : (userProvider.userObj.profilePhoto?.trim() ?? '');

    return Scaffold(
      backgroundColor: selectedThemeData.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: selectedThemeData.primaryColor,
        title: const Text("Edit Profile"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_sharp, color: Colors.white),
          onPressed: () async {
            final shouldPop = await showDialog<bool>(
              context: context,
              builder: (BuildContext context) {
                return CupertinoAlertDialog(
                  title: const Text("Discard Changes?"),
                  content: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      "Are you sure you want to go back?",
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(
                        "Cancel",
                        style: TextStyle(color: selectedThemeData.canvasColor),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        userProvider.profileController.clear();
                        Navigator.of(context).pop(true);
                      },
                      child: Text(
                        "Discard",
                        style: TextStyle(color: selectedThemeData.primaryColor),
                      ),
                    ),
                  ],
                );
              },
            );

            if ((shouldPop ?? false) && context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SizedBox(
                width: ResponsiveWidget.isMobile(context) ? double.infinity : 400,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        ProfileImageWidget(
                          imageUrl: profilePhoto,
                          radius: 50,
                          backgroundColor: selectedThemeData.cardColor,
                          iconColor: selectedThemeData.primaryColor,
                          iconSize: 50,
                        ),
                        if (userProvider.isUploading)
                          const Positioned.fill(
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                        InkWell(
                          onTap: userProvider.isUploading
                              ? null
                              : () => userProvider.pickImage(),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selectedThemeData.cardColor,
                              border: Border.all(
                                color: selectedThemeData.canvasColor,
                                width: 0.5,
                              ),
                            ),
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.edit,
                              color: selectedThemeData.canvasColor,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      controller: userProvider.firstNameController,
                      focusNode: _focusNodes['firstName'],
                      applyTitleCase: true,
                      label: 'Enter First Name',
                      isName: true,
                      hintText: 'Enter a valid name',
                      isValidator: true,
                      textInputType: TextInputType.name,
                    ),
                    CustomTextField(
                      controller: userProvider.lastNameController,
                      focusNode: _focusNodes['lastName'],
                      applyTitleCase: true,
                      label: 'Enter Last Name',
                      isName: true,
                      hintText: 'Enter a valid name',
                      isValidator: true,
                      textInputType: TextInputType.name,
                    ),
                    CustomTextField(
                      controller: userProvider.emailController,
                      focusNode: _focusNodes['email'],
                      label: 'Email',
                      isEmail: true,
                      isValidator: true,
                      hintText: 'Enter a valid Email',
                      textInputType: TextInputType.emailAddress,
                    ),
                    CustomTextField(
                      controller: userProvider.mobileController,
                      focusNode: _focusNodes['mobile'],
                      label: 'Contact Number',
                      isPhoneNumber: true,
                      isValidator: true,
                      hintText: 'Enter a valid Mobile Number',
                      textInputType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    /// ================= LOCATION FIELDS =================
                    _buildDropdownField(
                      label: 'Country',
                      value: userProvider.countryController.text.trim().isNotEmpty
                          ? userProvider.countryController.text.trim()
                          : null,
                      items: countries,
                      isLoading: isLoadingCountries,
                      onChanged: (val) async {
                        userProvider.countryController.text = val ?? '';
                        userProvider.stateController.clear();
                        userProvider.districtController.clear();
                        userProvider.newTalukaController.clear();
                        setState(() {
                          states = [];
                          districts = [];
                        });
                        if (val != null) {
                          await _loadStates(val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownField(
                      label: 'State',
                      value: userProvider.stateController.text.trim().isNotEmpty &&
                              states.contains(userProvider.stateController.text.trim())
                          ? userProvider.stateController.text.trim()
                          : null,
                      items: states,
                      isLoading: isLoadingStates,
                      onChanged: (val) async {
                        userProvider.stateController.text = val ?? '';
                        userProvider.districtController.clear();
                        userProvider.newTalukaController.clear();
                        setState(() => districts = []);
                        if (val != null) {
                          await _loadDistricts(
                            userProvider.countryController.text.trim(),
                            val,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownField(
                      label: 'District',
                      value: userProvider.districtController.text.trim().isNotEmpty &&
                              districts.contains(userProvider.districtController.text.trim())
                          ? userProvider.districtController.text.trim()
                          : null,
                      items: districts,
                      isLoading: isLoadingDistricts,
                      onChanged: (val) {
                        userProvider.districtController.text = val ?? '';
                        userProvider.newTalukaController.clear();
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: userProvider.newTalukaController,
                      label: 'Taluka',
                      hintText: 'Enter Taluka',
                      textInputType: TextInputType.text,
                    ),
                    CustomTextField(
                      controller: userProvider.cityController,
                      focusNode: _focusNodes['city'],
                      label: 'City / Locality',
                      hintText: 'Enter City',
                      textInputType: TextInputType.text,
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedThemeData.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: userProvider.isUploading ||
                              userProvider.isUpdatingProfile
                          ? null
                          : () async {
                              final errors =
                                  userProvider.validateProfileUpdate();
                              final formIsValid =
                                  _formKey.currentState?.validate() ?? false;
                              if (!formIsValid || errors.isNotEmpty) {
                                CustomToast.show(
                                  context,
                                  'Please complete all required fields.',
                                  isSuccess: false,
                                );
                                final firstInvalidFocus = errors.isEmpty
                                    ? null
                                    : _focusNodes[errors.keys.first];
                                firstInvalidFocus?.requestFocus();
                                return;
                              }
                              var result = await userProvider.updateUser();
                              if (!context.mounted) return;
                              if (result['success'] == true) {
                                final prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.setBool('isLoggedIn', true);
                                if (!context.mounted) return;

                                CustomToast.show(
                                  context,
                                  "Profile updated successfully!",
                                  isSuccess: true,
                                );
                                Navigator.of(context).pop();
                              } else {
                                CustomToast.show(
                                  context,
                                  'Failure: ${result['message']}',
                                  isSuccess: false,
                                );
                              }
                            },
                      child: Center(
                        child: userProvider.isUploading ||
                                userProvider.isUpdatingProfile
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                "Save",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    bool isLoading = false,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.canvasColor,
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
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          hint: Text('Select $label'),
          items: items
              .map((item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ))
              .toList(),
          onChanged: items.isEmpty ? null : onChanged,
        ),
      ],
    );
  }
}
