import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/app/widgets/show_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final userProvider = context.watch<UserProvider>();
    final theme = themeProvider.getTheme;

    return Dialog(
      backgroundColor: theme.cardColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min, // ⭐ IMPORTANT (auto height)
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// ❌ Close Button
                Align(
                  alignment: Alignment.topCenter,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Add New User",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                /// First Name
                CustomTextField(
                  controller: userProvider.newFirstNameController,
                  hintText: "Enter your first name",
                  label: "First Name",
                  textInputType: TextInputType.name,
                  capitalization: TextCapitalization.words,
                  isValidator: true,
                ),

                /// Last Name
                CustomTextField(
                  controller: userProvider.newLastNameController,
                  hintText: "Enter your last name",
                  label: "Last Name",
                  textInputType: TextInputType.name,
                  capitalization: TextCapitalization.words,
                  isValidator: true,
                ),

                /// Mobile
                CustomTextField(
                  controller: userProvider.newMobileController,
                  hintText: "Enter your contact number",
                  label: "Contact Number",
                  textInputType: TextInputType.phone,
                  isPhoneNumber: true,
                  capitalization: TextCapitalization.none,
                  isValidator: true,
                ),

                const SizedBox(height: 20),

                /// Next Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: () => _handleSignUp(userProvider),
                  child: const Text(
                    "Next",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ================= SIGNUP =================
  Future<void> _handleSignUp(UserProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final firstName = provider.newFirstNameController.text.trim();
    final lastName = provider.newLastNameController.text.trim();
    final mobile = provider.newMobileController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      CustomToast.show(context, 'Please enter a valid name.', isSuccess: false);
      return;
    }

    if (mobile.isEmpty || mobile.length < 10) {
      CustomToast.show(context, 'Please enter a valid mobile number.',
          isSuccess: false);
      return;
    }

    final result = await provider.createUser();
    showToast(result['message']);

    if (result['success'] == true) {
      Navigator.pop(context);
      _clearData(provider);
    }
  }

  void _clearData(UserProvider userProvider) {
    userProvider.newFirstNameController.clear();
    userProvider.newLastNameController.clear();
    userProvider.newEmailController.clear();
    userProvider.newMobileController.clear();
    userProvider.newPasswordController.clear();
    userProvider.newConfirmPasswordController.clear();
    userProvider.newDobController.clear();
    userProvider.newStateController.clear();
    userProvider.newDistrictController.clear();
    userProvider.newTalukaController.clear();
    userProvider.newProfileController.clear();
    userProvider.selectedGender = null;
    userProvider.selectedLanguages = [];
  }
}
