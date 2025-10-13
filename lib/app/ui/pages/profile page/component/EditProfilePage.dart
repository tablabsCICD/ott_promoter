import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getData();
    });
  }

  Future<void> getData() async {
    final localSharePreferences = LocalSharePreferences();
    final user = await localSharePreferences.getUser();

    if (user != null) {
      if (mounted) {
        await Provider.of<UserProvider>(context, listen: false)
            .getUserById(user.id!);
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Future<void> _saveProfile() async {
  //   if (_formKey.currentState!.validate()) {
  //     final userProvider = Provider.of<UserProvider>(context, listen: false);
  //     var result = await userProvider.updateUser();
  //     if (result['success'] == true) {
  //       print(result['message']);

  //       CustomToast.show(
  //         context,
  //         'Profile updated successfully!',
  //         isSuccess: true,
  //       );
  //       Navigator.of(context).pop();
  //     } else {
  //       CustomToast.show(
  //         context,
  //         'Failure: ${result['message']}',
  //         isSuccess: false,
  //       );
  //     }
  //   } else {
  //     CustomToast.show(
  //       context,
  //       'Fill all data',
  //       isSuccess: false,
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);
    var selectedThemeData = themeProvider.getTheme;
    // return Consumer<UserProvider>(builder: (context, provider, child) {
    UserProvider userProvider = Provider.of<UserProvider>(context);

    //   if (user == null) {
    //     return const Center(child: CircularProgressIndicator());
    //   }

    return Scaffold(
      backgroundColor: selectedThemeData.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: selectedThemeData.primaryColor,
        //title: Text(user.firstNameController.text ?? '-'),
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
                  SizedBox(
                    height: 150,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        // Circular image
                        Hero(
                          tag: 'profile',
                          child: CircleAvatar(
                            radius: 50, // Adjust the radius as needed
                            backgroundColor: selectedThemeData.cardColor,
                            foregroundImage: NetworkImage(
                              userProvider.profileController.text,
                            ),
                          ),
                        ),
                        // Edit icon
                        InkWell(
                          onTap: () async {
                            await userProvider.pickImage();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedThemeData.canvasColor,
                                width: 0.5,
                              ),
                              color: selectedThemeData
                                  .cardColor, // Background color of the icon
                            ),
                            padding:
                                EdgeInsets.all(8.0), // Adjust padding as needed
                            child: Icon(
                              Icons.edit,
                              color: selectedThemeData
                                  .canvasColor, // Color of the icon
                              size: 20, // Adjust the size as needed
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                  SizedBox(
                    height: 20,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: ResponsiveWidget.isMobile(context)
                          ? double.infinity
                          : 400,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: selectedThemeData.primaryColor,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6)),
                        ),
                        onPressed: () async {
                          var result = await userProvider.updateUser();
                          if (result['success'] == true) {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('isLoggedIn', true);

                            CustomToast.show(
                                context, "Profile updated successfully!",
                                isSuccess: true);

                            Navigator.of(context).pop();
                          } else {
                            CustomToast.show(
                                context, 'Failure: ${result['message']}',
                                isSuccess: false);
                          }
                        },
                        child: Center(
                          child: Text(
                            "Save",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
    //});
  }
}
