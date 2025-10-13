import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/app/widgets/show_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddUserPage extends StatefulWidget {
  //final void Function(UserRequest) onAdd;

  const AddUserPage({
    //required this.onAdd,
    super.key,
  });

  @override
  _AddUserPageState createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final _formKey = GlobalKey<FormState>(); // GlobalKey for Form validation

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context, listen: true);
    var userProvider = Provider.of<UserProvider>(context, listen: true);
    var selectedThemeData = themeProvider.getTheme;
    var selectedPromoterLevel =
        Provider.of<PromoterProvider>(context, listen: false).getCurrentLevel();
    return Dialog(
      // appBar: AppBar(
      //   backgroundColor: selectedThemeData.scaffoldBackgroundColor,
      // ),
      backgroundColor: selectedThemeData.cardColor,

      child: SizedBox(
        width: ResponsiveWidget.isMobile(context) ? double.infinity : 500,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Positioned(
                  right: 10,
                  top: 10,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.clear_outlined,
                    ),
                  ),
                ),
                Center(
                  child: SizedBox(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: SizedBox(
                        width: ResponsiveWidget.isMobile(context)
                            ? double.infinity
                            : 400,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 20,
                              ),
                              // Padding(
                              //   padding: const EdgeInsets.all(8.0),
                              //   child: GestureDetector(
                              //     onTap: () async {
                              //       await userProvider.pickImage();
                              //     },
                              //     child: CircleAvatar(
                              //       radius: 50,
                              //       backgroundImage: userProvider
                              //               .newProfileController.text.isNotEmpty
                              //           ? NetworkImage(
                              //               userProvider.newProfileController.text)
                              //           : null,
                              //       backgroundColor: Colors.grey[300],
                              //       child: userProvider
                              //               .newProfileController.text.isEmpty
                              //           ? Icon(Icons.add_a_photo,
                              //               color: Colors.grey[600], size: 50)
                              //           : null,
                              //     ),
                              //   ),
                              // ),
                              CustomTextField(
                                controller: userProvider.newFirstNameController,
                                hintText: "Enter your first name",
                                label: "First Name",
                                textInputType: TextInputType.name,
                                capitalization: TextCapitalization.words,
                                isValidator: true,
                              ),
                              CustomTextField(
                                controller: userProvider.newLastNameController,
                                hintText: "Enter your last name",
                                label: "Last Name",
                                textInputType: TextInputType.name,
                                capitalization: TextCapitalization.words,
                                isValidator: true,
                              ),
                              // CustomTextField(
                              //   controller: userProvider.newEmailController,
                              //   hintText: "Enter your email",
                              //   label: "Email",
                              //   textInputType: TextInputType.emailAddress,
                              //   isEmail: true,
                              //   capitalization: TextCapitalization.none,
                              //   isValidator: true,
                              // ),
                              CustomTextField(
                                controller: userProvider.newMobileController,
                                hintText: "Enter your contact cumber",
                                label: "Contact Number",
                                textInputType: TextInputType.number,
                                isPhoneNumber: true,
                                capitalization: TextCapitalization.none,
                                isValidator: true,
                              ),
                              // CustomTextField(
                              //   controller: userProvider.emailController,
                              //   hintText: "Enter your email id",
                              //   label: "Email (optional)",
                              //   textInputType: TextInputType.emailAddress,
                              //   isEmail: true,
                              //   capitalization: TextCapitalization.none,
                              // ),
                              // CustomTextField(
                              //   controller: userProvider.newPasswordController,
                              //   hintText: "Enter your password",
                              //   label: "Password",
                              //   textInputType: TextInputType.text,
                              //   isPassword: true,
                              //   isValidator: true,
                              // ),
                              // CustomTextField(
                              //   controller:
                              //       userProvider.newConfirmPasswordController,
                              //   hintText: "Confirm your password",
                              //   label: "Confirm Password",
                              //   textInputType: TextInputType.text,
                              //   isPassword: true,
                              //   isValidator: true,
                              // ),
                              // selectedPromoterLevel == 'National'
                              //     ? CustomTextField(
                              //         controller:
                              //             userProvider.newStateController,
                              //         hintText: "Enter State",
                              //         label: "State",
                              //         textInputType: TextInputType.text,
                              //         capitalization:
                              //             TextCapitalization.characters,
                              //         isValidator:
                              //             selectedPromoterLevel == 'National'
                              //                 ? true
                              //                 : false,
                              //       )
                              //     : SizedBox(),
                              // //SizedBox(height: 10),
                              // selectedPromoterLevel == 'National' ||
                              //         selectedPromoterLevel == 'State'
                              //     ? CustomTextField(
                              //         controller:
                              //             userProvider.newDistrictController,
                              //         hintText: "Enter District",
                              //         label: "District",
                              //         textInputType: TextInputType.text,
                              //         capitalization:
                              //             TextCapitalization.characters,
                              //         isValidator: selectedPromoterLevel ==
                              //                     'National' ||
                              //                 selectedPromoterLevel == 'State'
                              //             ? true
                              //             : false,
                              //       )
                              //     : SizedBox(),
                              // //SizedBox(height: 10),
                              // selectedPromoterLevel == 'National' ||
                              //         selectedPromoterLevel == 'State' ||
                              //         selectedPromoterLevel == 'District'
                              //     ? CustomTextField(
                              //         controller:
                              //             userProvider.newTalukaController,
                              //         hintText: "Enter Taluka",
                              //         label: "Taluka",
                              //         textInputType: TextInputType.text,
                              //         capitalization:
                              //             TextCapitalization.characters,
                              //         isValidator:
                              //             selectedPromoterLevel == 'National' ||
                              //                     selectedPromoterLevel ==
                              //                         'State' ||
                              //                     selectedPromoterLevel ==
                              //                         'District'
                              //                 ? true
                              //                 : false,
                              //       )
                              //     : SizedBox(),
                              //SizedBox(height: 10),
                              // const SizedBox(height: 15),
                              // Row(
                              //   mainAxisAlignment:
                              //       MainAxisAlignment.spaceBetween,
                              //   children: [
                              //     _buildGenderButton(
                              //         "Male", selectedThemeData, userProvider),
                              //     _buildGenderButton("Female",
                              //         selectedThemeData, userProvider),
                              //     _buildGenderButton(
                              //         "Other", selectedThemeData, userProvider),
                              //   ],
                              // ),
                              const SizedBox(height: 25),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      selectedThemeData.primaryColor,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                onPressed: () {
                                  _handleSignUp(userProvider);
                                },
                                child: const Center(
                                  child: Text(
                                    "Next",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 15),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Widget _buildGenderButton(
  //     String gender, ThemeData selectedThemeData, UserProvider userProvider) {
  //   return GestureDetector(
  //     onTap: () => setState(() => userProvider.newSelectedGender = gender),
  //     child: Container(
  //       height: 35,
  //       width: 90,
  //       decoration: BoxDecoration(
  //         color: selectedThemeData.cardColor,
  //         border: Border.all(
  //           width: userProvider.newSelectedGender == gender ? 2 : 0.5,
  //           color: userProvider.newSelectedGender == gender
  //               ? selectedThemeData.primaryColor
  //               : selectedThemeData.canvasColor,
  //         ),
  //         borderRadius: BorderRadius.circular(15),
  //       ),
  //       child: Center(
  //         child: Text(
  //           gender,
  //           style: TextStyle(
  //             color: userProvider.newSelectedGender == gender
  //                 ? selectedThemeData.primaryColor
  //                 : selectedThemeData.canvasColor,
  //             fontWeight: userProvider.newSelectedGender == gender
  //                 ? FontWeight.bold
  //                 : FontWeight.normal,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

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
    //userProvider.newCountryController.clear();
    userProvider.newStateController.clear();
    userProvider.newDistrictController.clear();
    userProvider.newTalukaController.clear();
    userProvider.newProfileController.clear();
    userProvider.selectedGender = null;
    userProvider.selectedLanguages = [];
  }
}
