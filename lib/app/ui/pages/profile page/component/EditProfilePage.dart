import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => getData());
  }

  Future<void> getData() async {
    final localSharePreferences = LocalSharePreferences();
    final user = await localSharePreferences.getUser();
    if (user != null && mounted) {
      await Provider.of<UserProvider>(context, listen: false)
          .getUserById(user.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);
    var selectedThemeData = themeProvider.getTheme;
    UserProvider userProvider = Provider.of<UserProvider>(context);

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
                  content: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: const Text(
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

            if (shouldPop ?? false) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: Center(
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
                      Hero(
                        tag: 'profile',
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: selectedThemeData.cardColor,
                          backgroundImage: userProvider
                                  .profileController.text.isNotEmpty
                              ? NetworkImage(
                                  userProvider.profileController.text)
                              : userProvider.userObj.profilePhoto!.isNotEmpty
                                  ? NetworkImage(
                                      userProvider.userObj.profilePhoto!)
                                  : AssetImage(ImageConstant.profile),
                        ),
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
                    label: 'Enter First Name',
                    isName: true,
                    hintText: 'Enter a valid name',
                    isValidator: true,
                    textInputType: TextInputType.name,
                  ),
                  CustomTextField(
                    controller: userProvider.lastNameController,
                    label: 'Enter Last Name',
                    isName: true,
                    hintText: 'Enter a valid name',
                    isValidator: true,
                    textInputType: TextInputType.name,
                  ),
                  CustomTextField(
                    controller: userProvider.emailController,
                    label: 'Email',
                    isEmail: true,
                    isValidator: true,
                    hintText: 'Enter a valid Email',
                    textInputType: TextInputType.emailAddress,
                  ),
                  CustomTextField(
                    controller: userProvider.mobileController,
                    label: 'Contact Number',
                    isPhoneNumber: true,
                    isValidator: true,
                    hintText: 'Enter a valid Mobile Number',
                    textInputType: TextInputType.number,
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedThemeData.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: userProvider.isUploading
                        ? null
                        : () async {
                            var result = await userProvider.updateUser();
                            if (result['success'] == true) {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setBool('isLoggedIn', true);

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
                      child: userProvider.isUploading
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
    );
  }
}
