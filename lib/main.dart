import 'package:flutter/material.dart';
import 'package:promoter_ott/app/config/routes/route_generator.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/access_control_provider.dart';
import 'package:promoter_ott/app/provider/app_version_provider.dart';
import 'package:promoter_ott/app/provider/count_dashboard_provider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/language_provider.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/app/provider/notification_provider.dart';
import 'package:promoter_ott/app/provider/promoter_percentage_provider.dart';
import 'package:promoter_ott/app/provider/promoter_list_provider.dart';
import 'package:promoter_ott/app/provider/settlement_provider.dart';
import 'package:promoter_ott/app/provider/summary_access_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/ticket_raised_provider.dart';
import 'package:promoter_ott/app/provider/transactionProvider.dart';
import 'package:promoter_ott/app/provider/user_list_provider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/provider/promoter_wallet_provider.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/SplashScreen.dart';
import 'package:provider/provider.dart';
import 'package:promoter_ott/app/core/storage/storage_service.dart';
import 'package:promoter_ott/app/core/storage/storage_keys.dart';
import 'package:promoter_ott/app/core/services/app_update_coordinator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await StorageService.instance.initialize();
  final preferences = StorageService.instance.preferences;

  // Check theme preference
  final themeBool = await preferences.getThemeMode() == 'dark';

  // The persisted session is the source of truth on a browser reload. The
  // legacy boolean flags can be absent in older sessions or become stale, so
  // requiring them here incorrectly sends an authenticated user to login.
  final accessToken = await StorageService.instance.auth.getAccessToken();
  final hasPersistedUser = StorageService.instance.rawPreferences
      .getString(StorageKeys.legacyCurrentUser)
      ?.trim()
      .isNotEmpty ??
      false;
  final isLoggedIn = accessToken != null && hasPersistedUser;

  if (isLoggedIn && !await preferences.isLoggedIn()) {
    await Future.wait([
      StorageService.instance.rawPreferences
          .setBool(StorageKeys.legacyLoggedIn, true),
      StorageService.instance.rawPreferences
          .setBool(StorageKeys.legacyLoggedInAlias, true),
    ]);
  }

  // Initialize Firebase

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(
            preferences: preferences,
            isDark: themeBool,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => PromoterProvider(PromoterLevel.National),
        ),
        ChangeNotifierProvider(
          create: (context) => UserProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => CountDashboardProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => UserListProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => PromoterListProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => PromoterPercentageProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettlementProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => TicketRaisedProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => GraphProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => LocationFilterProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => SummaryAccessProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AccessControlProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AppVersionProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => PromoterWalletProvider(),
        ),
      ],
      child: MyApp(
        isLoggedIn: isLoggedIn,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  static final navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final platformRoute = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    final initialRoute = platformRoute == AppRoutes.privacyPolicy
        ? AppRoutes.privacyPolicy
        : AppRoutes.entry;

    return Consumer<ThemeProvider>(
      builder: (context, ThemeProvider themeNotifier, child) {
        return AppUpdateCoordinator(
          navigatorKey: navigatorKey,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            theme: themeNotifier.getTheme,
            debugShowCheckedModeBanner: false,
            onGenerateRoute: RouteGenerator.generateRoute,
            initialRoute: initialRoute,
            onGenerateInitialRoutes: (routeName) {
              if (routeName == AppRoutes.privacyPolicy) {
                return [
                  RouteGenerator.generateRoute(
                    const RouteSettings(name: AppRoutes.privacyPolicy),
                  ),
                ];
              }
              return [
                MaterialPageRoute(
                  builder: (_) => SplashScreen(
                    isLoggedIn: isLoggedIn,
                  ),
                  settings: RouteSettings(name: AppRoutes.entry),
                )
              ];
            },
          ),
        );
      },
    );
  }
}
