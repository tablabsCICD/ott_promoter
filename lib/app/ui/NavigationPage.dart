import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/app_constant.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/access_control_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/ui/pages/dashboard%20page/DashboardPage.dart';
import 'package:promoter_ott/app/ui/pages/manage%20promoter%20page/ManagePromoterPage.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/ManageUserPage.dart';
import 'package:promoter_ott/app/ui/pages/notification%20page/NotificationPage.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/ProfilePage.dart';
import 'package:promoter_ott/app/ui/pages/promoter_percentage_page/promoter_percentage_page.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/wallet_page.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/SettlementPage.dart';
import 'package:promoter_ott/app/ui/pages/transaction%20page/TransactionPage.dart';
import 'package:promoter_ott/app/widgets/profile_image_widget.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({
    super.key,
    this.initialPageTitle = 'Dashboard',
  });

  final String initialPageTitle;

  @override
  _NavigationPageState createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool _initialPageSelected = false;

  @override
  void initState() {
    super.initState();
    getData();
    initializePromoterLevel(context);
  }

  Future<void> getData() async {
    if (!mounted) return;
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.loadUserFromStorage();

    final localSharePreferences = LocalSharePreferences();
    final user = await localSharePreferences.getUser();

    if (user != null && user.id != null && mounted) {
      await userProvider.getUserById(user.id!);
    }
  }

  static Future<void> initializePromoterLevel(BuildContext context) async {
    final promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();

    if (promoter != null && promoter.level != null) {
      final promoterLevel = _getPromoterLevelEnum(promoter.level!);
      await Provider.of<AccessControlProvider>(context, listen: false)
          .fetchLatestByPromoterLevel(promoter.level ?? "Taluka");
      if (promoterLevel != null) {
        Provider.of<PromoterProvider>(context, listen: false)
            .updateLevel(promoterLevel);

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
      case 'influencer':
        return PromoterLevel.Influencer;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    var selectedThemeData = themeProvider.getTheme;
    bool isDark = selectedThemeData.brightness == Brightness.dark;
    final accessControlProvider = Provider.of<AccessControlProvider>(context);
    final promoterLevel = context.watch<PromoterProvider>().getCurrentLevel();
    final isTalukaPromoter =
        promoterLevel.trim().toLowerCase() == 'taluka';
    late final List<PageData> pages;
    pages = [
      PageData(
        title: 'Dashboard',
        icon: Icons.dashboard,
        page: DashboardPage(
          onNavigateToDrawerPage: (title) => _selectDrawerPage(pages, title),
        ),
      ),
      if (accessControlProvider.canManageUsers)
        PageData(
          title: 'Manage User',
          icon: Icons.people_alt_rounded,
          page: ManageUserPage(),
        ),
      if (!isTalukaPromoter)
        PageData(
          title: 'Manage Promoters',
          icon: Icons.supervisor_account,
          page: const ManagePromoterPage(),
        ),
      PageData(
        title: 'My Percentage',
        icon: Icons.percent_rounded,
        page: const PromoterPercentagePage(),
      ),
      PageData(
        title: 'Wallet',
        icon: Icons.account_balance_wallet_rounded,
        page: const WalletPage(),
      ),
      if (accessControlProvider.canManageTrasaction)
        PageData(
          title: 'Transaction',
          icon: Icons.currency_rupee_sharp,
          page: const TransactionPage(),
        ),
      PageData(
        title: 'Settlements',
        icon: Icons.receipt_long_rounded,
        page: const SettlementPage(),
      ),
      PageData(
        title: 'Profile',
        icon: Icons.account_circle_sharp,
        page: const ProfilePage(),
      ),
    ];
    if (!_initialPageSelected) {
      final initialIndex =
          pages.indexWhere((page) => page.title == widget.initialPageTitle);
      if (initialIndex >= 0) {
        _selectedIndex = initialIndex;
        _initialPageSelected = true;
      }
    }
    if (_selectedIndex >= pages.length) _selectedIndex = 0;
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

  void _selectDrawerPage(List<PageData> pages, String title) {
    final index = pages.indexWhere((page) => page.title == title);
    if (index >= 0 && mounted) {
      setState(() => _selectedIndex = index);
    }
  }

  Widget _buildDrawerContent(BuildContext context, List<PageData> pages) {
    var themeProvider = Provider.of<ThemeProvider>(context, listen: true);
    var userProvider = Provider.of<UserProvider>(context, listen: true);
    var selectedThemeData = themeProvider.getTheme;
    bool isDark = selectedThemeData.brightness == Brightness.dark;

    final user = userProvider.userObj;
    final fullName = '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim();
    final displayName = fullName.isNotEmpty ? fullName : 'Partner';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: selectedThemeData.primaryColor,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ProfileImageWidget(
                imageUrl: user.profilePhoto,
                radius: 30,
                backgroundColor: selectedThemeData.cardColor,
                iconColor: selectedThemeData.primaryColor,
              ),
              const SizedBox(height: 8),
              Text(
                displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(
                Icons.notifications_active,
                color: selectedThemeData.canvasColor,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NotificationPage(),
                ),
              ),
            ),
            const Spacer(),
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
