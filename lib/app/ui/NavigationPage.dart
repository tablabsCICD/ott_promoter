import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/app_constant.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/ui/pages/dashboard%20page/DashboardPage.dart';
import 'package:promoter_ott/app/ui/pages/help%20desk/help_desk_page.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/ManagePromoterPage.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/ManageUserPage.dart';
import 'package:promoter_ott/app/ui/pages/notification%20page/NotificationPage.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/ProfilePage.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/SettlementPage.dart';
import 'package:promoter_ott/app/ui/pages/transaction%20page/TransactionPage.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavigationPage extends StatefulWidget {
  //final bool showWelcomeConfetti;
  const NavigationPage({
    super.key,
    //this.showWelcomeConfetti = false,
  });

  @override
  _NavigationPageState createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  //late ConfettiController _confettiController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    getData();
    initializePromoterLevel(context);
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

  static Future<void> initializePromoterLevel(BuildContext context) async {
    final promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();

    if (promoter != null && promoter.level != null) {
      final promoterLevel = _getPromoterLevelEnum(promoter.level!);

      if (promoterLevel != null) {
        // Update provider
        Provider.of<PromoterProvider>(context, listen: false)
            .updateLevel(promoterLevel);

        // Store in shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('promoterLevel', promoter.level!);
      }
    }
  }

  static PromoterLevel? _getPromoterLevelEnum(String level) {
    switch (level.toLowerCase()) {
      case 'national':
        return PromoterLevel.National;
      case 'state':
        return PromoterLevel.State;
      case 'district':
        return PromoterLevel.District;
      case 'taluka':
        return PromoterLevel.Taluka;
      default:
        return null;
    }
  }

  // @override
  // void initState() {
  //   super.initState();
  //   _confettiController =
  //       ConfettiController(duration: const Duration(seconds: 2));
  //   if (widget.showWelcomeConfetti) {
  //     Future.delayed(Duration(milliseconds: 300), () {
  //       _confettiController.play();
  //     });
  //   }
  //   //_initializePromoterLevel();
  // }

  // @override
  // void dispose() {
  //   _confettiController.dispose();
  //   super.dispose();
  // }

  // Future<void> _initializePromoterLevel() async {
  //   PromoterObject? promoter =
  //       await LocalSharePreferences.localSharePreferences.getPromoter();
  //   if (promoter != null) {
  //     final promoterLevel = _getPromoterLevelEnum(promoter.level!);
  //     if (promoterLevel != null) {
  //       Provider.of<PromoterProvider>(context, listen: false)
  //           .updateLevel(promoterLevel);
  //     }
  //   }
  // }

  // PromoterLevel? _getPromoterLevelEnum(String level) {
  //   switch (level.toLowerCase()) {
  //     case 'national':
  //       return PromoterLevel.National;
  //     case 'state':
  //       return PromoterLevel.State;
  //     case 'district':
  //       return PromoterLevel.District;
  //     case 'taluka':
  //       return PromoterLevel.Taluka;
  //     default:
  //       return null;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    var selectedThemeData = themeProvider.getTheme;
    bool isDark = selectedThemeData.brightness == Brightness.dark;
    final selectedPromoterLevel =
        Provider.of<PromoterProvider>(context, listen: false).getCurrentLevel();
    final List<PageData> pages = selectedPromoterLevel == "National"
        ? [
            PageData(
              title: 'Dashboard',
              icon: Icons.dashboard,
              page: const DashboardPage(),
            ),
            PageData(
              title: 'Manage Promoters',
              icon: Icons.supervisor_account,
              page: const ManagePromoterPage(),
            ),
            // PageData(
            //   title: 'Manage User',
            //   icon: Icons.people_alt_rounded,
            //   page: ManageUserPage(),
            // ),
            PageData(
              title: 'Transaction',
              icon: Icons.currency_rupee_sharp,
              page: const TransactionPage(),
            ),
            // PageData(
            //   title: 'Documents Page',
            //   icon: Icons.document_scanner_outlined,
            //   page: DocumentsPage(),
            // ),
            PageData(
              title: 'Settlement Page',
              icon: Icons.transform_sharp,
              page: SettlementPage(),
            ),
            PageData(
              title: 'Suggestions',
              icon: Icons.support_agent_sharp,
              page: HelpDeskPage(),
            ),
            PageData(
              title: 'Profile',
              icon: Icons.account_circle_sharp,
              page: const ProfilePage(),
            ),
          ]
        : selectedPromoterLevel == "State"
            ? [
                PageData(
                  title: 'Dashboard',
                  icon: Icons.dashboard,
                  page: const DashboardPage(),
                ),
                PageData(
                  title: 'Manage Promoters',
                  icon: Icons.supervisor_account,
                  page: const ManagePromoterPage(),
                ),
                // PageData(
                //   title: 'Manage User',
                //   icon: Icons.people_alt_rounded,
                //   page: ManageUserPage(),
                // ),
                PageData(
                  title: 'Transaction',
                  icon: Icons.currency_rupee_sharp,
                  page: const TransactionPage(),
                ),
                // PageData(
                //   title: 'Documents Page',
                //   icon: Icons.document_scanner_outlined,
                //   page: DocumentsPage(),
                // ),
                PageData(
                  title: 'Settlement Page',
                  icon: Icons.transform_sharp,
                  page: SettlementPage(),
                ),
                PageData(
                  title: 'Suggestions',
                  icon: Icons.support_agent_sharp,
                  page: HelpDeskPage(),
                ),
                PageData(
                  title: 'Profile',
                  icon: Icons.account_circle_sharp,
                  page: const ProfilePage(),
                ),
              ]
            : selectedPromoterLevel == "District"
                ? [
                    PageData(
                      title: 'Dashboard',
                      icon: Icons.dashboard,
                      page: const DashboardPage(),
                    ),
                    PageData(
                      title: 'Manage Promoters',
                      icon: Icons.supervisor_account,
                      page: const ManagePromoterPage(),
                    ),
                    // PageData(
                    //   title: 'Manage User',
                    //   icon: Icons.people_alt_rounded,
                    //   page: ManageUserPage(),
                    // ),
                    PageData(
                      title: 'Transaction',
                      icon: Icons.currency_rupee_sharp,
                      page: const TransactionPage(),
                    ),
                    // PageData(
                    //   title: 'Documents Page',
                    //   icon: Icons.document_scanner_outlined,
                    //   page: DocumentsPage(),
                    // ),
                    PageData(
                      title: 'Settlement Page',
                      icon: Icons.transform_sharp,
                      page: SettlementPage(),
                    ),
                    PageData(
                      title: 'Profile',
                      icon: Icons.account_circle_sharp,
                      page: const ProfilePage(),
                    ),
                  ]
                : [
                    PageData(
                      title: 'Dashboard',
                      icon: Icons.dashboard,
                      page: const DashboardPage(),
                    ),
                    // PageData(
                    //   title: 'Manage User',
                    //   icon: Icons.people_alt_rounded,
                    //   page: ManageUserPage(),
                    // ),
                    PageData(
                      title: 'Transaction',
                      icon: Icons.currency_rupee_sharp,
                      page: const TransactionPage(),
                    ),
                    // PageData(
                    //   title: 'Documents Page',
                    //   icon: Icons.document_scanner_outlined,
                    //   page: DocumentsPage(),
                    // ),
                    PageData(
                      title: 'Settlement Page',
                      icon: Icons.transform_sharp,
                      page: SettlementPage(),
                    ),
                    PageData(
                      title: 'Profile',
                      icon: Icons.account_circle_sharp,
                      page: const ProfilePage(),
                    ),
                  ];
    return Stack(
      children: [
        Scaffold(
          key: _scaffoldKey,
          appBar: ResponsiveWidget.isDesktop(context)
              ? null
              : AppBar(
                  surfaceTintColor: Colors.transparent,
                  centerTitle: true,
                  title: Text(
                    pages[_selectedIndex].title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: selectedThemeData.primaryColor,
                  leading: IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () => _scaffoldKey.currentState!.openDrawer(),
                  ),
                  actions: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NotificationPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.notifications_on_sharp,
                          color: Colors.white),
                    ),
                    IconButton(
                      icon: Icon(
                          isDark
                              ? Icons.wb_sunny_outlined
                              : Icons.nightlight_round,
                          color: selectedThemeData.canvasColor),
                      onPressed: () => themeProvider.toggleTheme(),
                    ),
                    // IconButton(
                    //   onPressed: () => setState(
                    //     () =>
                    //         _selectedIndex = selectedPromoterLevel == "National"
                    //             ? 6
                    //             : selectedPromoterLevel == "State"
                    //                 ? 6
                    //                 : selectedPromoterLevel == "District"
                    //                     ? 5
                    //                     : 4,
                    //   ),
                    //   icon: const Icon(Icons.account_circle_sharp,
                    //       color: Colors.white),
                    // ),
                  ],
                ),
          drawer: ResponsiveWidget.isDesktop(context)
              ? null
              : Drawer(
                  backgroundColor: selectedThemeData.cardColor,
                  child: _buildDrawerContent(context, pages),
                ),
          body: Row(
            children: [
              if (ResponsiveWidget.isDesktop(context))
                Container(
                  width: 250,
                  color: selectedThemeData.cardColor,
                  child: _buildDrawerContent(context, pages),
                ),
              Expanded(child: pages[_selectedIndex].page),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDrawerContent(BuildContext context, List<PageData> pages) {
    var themeProvider = Provider.of<ThemeProvider>(context, listen: true);
    var selectedThemeData = themeProvider.getTheme;
    bool isDark = selectedThemeData.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: selectedThemeData.primaryColor,
          ),
          child: Hero(
            tag: "logo",
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(25),
              child: Image.asset(
                ImageConstant.logo2,
              ),
            ),
          ),
        ),
        Row(
          children: [
            // Expanded(
            //   child: DropdownButton<PromoterLevel>(
            //     dropdownColor: selectedThemeData.cardColor,
            //     value: context.watch<PromoterProvider>().currentLevel,
            //     onChanged: (newLevel) => newLevel != null
            //         ? context.read<PromoterProvider>().updateLevel(newLevel)
            //         : null,
            //     items: PromoterLevel.values.map((level) {
            //       return DropdownMenuItem(
            //         value: level,
            //         child: Text(level.toString().split('.').last),
            //       );
            //     }).toList(),
            //   ),
            // ),
            Spacer(),
            IconButton(
              icon: Icon(
                  isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round,
                  color: selectedThemeData.canvasColor),
              onPressed: () => themeProvider.toggleTheme(),
            ),
          ],
        ),
        Expanded(
          child: ListView.builder(
            itemCount: pages.length,
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Icon(
                  pages[index].icon,
                  color: _selectedIndex == index
                      ? selectedThemeData.primaryColor
                      : selectedThemeData.canvasColor,
                ),
                title: Text(
                  pages[index].title,
                  style: TextStyle(
                    color: _selectedIndex == index
                        ? selectedThemeData.primaryColor
                        : selectedThemeData.canvasColor,
                  ),
                ),
                selected: _selectedIndex == index,
                onTap: () {
                  setState(() {
                    _selectedIndex = index;
                    if (!ResponsiveWidget.isDesktop(context)) {
                      Navigator.pop(context);
                    }
                  });
                },
              );
            },
          ),
        ),
        Column(
          children: [
            Text(
              "Version · ${AppConstant.appVersion}",
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "© Filmytell - All Rights Reserved.",
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 8,
              ),
            ),
            const SizedBox(height: 30),
          ],
        )
      ],
    );
  }
}

class PageData {
  final String title;
  final IconData icon;
  final Widget page;

  const PageData({required this.title, required this.icon, required this.page});
}
