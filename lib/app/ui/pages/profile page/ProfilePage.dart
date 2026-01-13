import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/constant/prefrense_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/ui/pages/help%20support%20page/HelpSupportPage.dart';
import 'package:promoter_ott/app/ui/pages/promoter_summary_listpage.dart/promoter_summary_list.dart';
import 'package:promoter_ott/app/ui/pages/notification%20page/NotificationPage.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/component/EditProfilePage.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/LoginCard.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:share_plus/share_plus.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).setValue();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    var selectedThemeData = themeProvider.getTheme;
    var promoterProvider =
        Provider.of<PromoterProvider>(context, listen: false);
    return Scaffold(
        body: Consumer<UserProvider>(builder: (context, userProvider, child) {
      return SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              Container(
                width: ResponsiveWidget.isMobile(context)
                    ? double.infinity
                    : 400, //double.infinity,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(70),
                    bottomRight: Radius.circular(70),
                  ),
                ),
                child: Column(
                  children: [
                    Hero(
                      tag: 'profile',
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: selectedThemeData.cardColor,
                        backgroundImage: userProvider
                                .userObj.profilePhoto!.isNotEmpty
                            ? NetworkImage(userProvider.userObj.profilePhoto!)
                            : AssetImage(ImageConstant.profile),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${promoterProvider.currentLevel.toString().split('.').last} Promoter',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      "${userProvider.userObj.firstName} ${userProvider.userObj.lastName}",
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Text(
                    //   "${userProvider.firstNameController.text} | ${userProvider.stateController.text} | ${userProvider.districtController.text} | ${userProvider.cityController.text}",
                    //   style: theme.textTheme.titleSmall?.copyWith(
                    //     color: Colors.white70,
                    //   ),
                    // ),
                    Text(
                      userProvider.userObj.emailId ?? '',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      userProvider.userObj.mobileNumber ?? '',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfilePage(),
                          ),
                        );
                      },
                      child: Text(
                        "Edit Profile",
                        style: TextStyle(
                          color: selectedThemeData.canvasColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              ProfileOption(
                icon: Icons.group,
                title: "Promoter Summary Requests",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PromoterSummaryList(),
                  ),
                ),
              ),
              ProfileOption(
                icon: Icons.support_agent_sharp,
                title: "Help",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HelpSupportPage(),
                  ),
                ),
              ),
              ProfileOption(
                icon: Icons.notifications,
                title: "Notifications",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationPage(),
                  ),
                ),
              ),
              ProfileOption(
                icon: Icons.share,
                title: 'Refer- ${userProvider.userObject.refferCode}',
                onTap: () {
                  Clipboard.setData(ClipboardData(
                      text: '${userProvider.userObject.refferCode}'));
                  // ScaffoldMessenger.of(context).showSnackBar(
                  //   SnackBar(content: Text('Copied to clipboard')),
                  // );
                  CustomToast.show(context, 'Refer code copied to clipboard');
                  Share.share(
                    '*Filmytell* – Stream. Discover. Enjoy.\n\n'
                    '*Download Now:* https://filmytell.app.link/download\n\n'
                    '*Referral Code:* ${userProvider.userObject.refferCode}\n'
                    'Use this code to unlock exclusive rewards and early access to premium features!\n\n'
                    '🎬 Discover, Watch & Collect the Latest Movies & TV!',
                  );
                },
              ),
              ProfileOption(
                icon: Icons.logout,
                title: "Logout",
                onTap: () {
                  _showCupertinoDialog(context);
                },
              ),
              const SizedBox(height: 350),
              // Text(
              //   'Referred by: ${userProvider.refferedByController.text}',
              //   style: const TextStyle(color: Colors.grey),
              // )
            ],
          ),
        ),
      );
    }));
  }

  void _showCupertinoDialog(BuildContext context) {
    final theme = Theme.of(context);

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text('Are you sure you want Logout?'),
        actions: [
          CupertinoDialogAction(
            textStyle: TextStyle(color: theme.canvasColor),
            child: Text('Cancel'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          CupertinoDialogAction(
            textStyle: TextStyle(color: theme.primaryColor),
            child: Text('Logout'),
            onPressed: () async {
              Navigator.of(context).pop(); // Close the dialog
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('isLoggedIn');
              LocalSharePreferences localSharePreferences =
                  LocalSharePreferences();
              localSharePreferences.setBool(
                  SharedPreferencesConstant.isLogin, false);
              print(
                  "check  SEtLogin ${await localSharePreferences.getBool(SharedPreferencesConstant.isLogin)}");
              localSharePreferences.setString(
                  SharedPreferencesConstant.currentUser, '');
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.login,
              );
            },
          ),
        ],
      ),
    );
  }
}

///////////////////////////// Profile Option Widget /////////////////////////////
class ProfileOption extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final double? balance;

  const ProfileOption({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.balance,
  });

  @override
  State<ProfileOption> createState() => _ProfileOptionState();
}

class _ProfileOptionState extends State<ProfileOption> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ResponsiveWidget.isMobile(context) ? double.infinity : 600,
      child: ListTile(
        leading: Icon(widget.icon, color: Theme.of(context).primaryColor),
        title:
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: widget.balance != null ? Text('₹ ${widget.balance}') : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: widget.onTap,
      ),
    );
  }
}
