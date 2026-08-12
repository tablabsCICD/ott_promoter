import 'package:flutter/material.dart';
import 'package:promoter_ott/app/ui/NavigationPage.dart';
import 'package:promoter_ott/app/ui/pages/help%20desk/help_desk_page.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/ManageUserPage.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/component/EditProfilePage.dart';
import 'package:promoter_ott/app/ui/pages/legal_document_page/PromoterPrivacyPolicyPage.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/promoter_details_page.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/LoginCard.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/OtpVerificationPage.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/SplashScreen.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/ForgotPasswordPage.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'routes.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => LoginCard(),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordPage(),
          settings: settings,
        );
      case AppRoutes.otpVerification:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final userId = args['userId'] is int
            ? args['userId'] as int
            : int.tryParse((args['userId'] ?? '').toString());
        return MaterialPageRoute(
          builder: (_) => OtpVerificationPage(
            username: (args['username'] ?? '').toString(),
            mobileNumber: (args['mobileNumber'] ?? '').toString(),
            userId: userId,
          ),
        );
      case AppRoutes.entry:
        final isLoggedIn = settings.arguments as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => SplashScreen(isLoggedIn: isLoggedIn),
        );
      case AppRoutes.navigation:
        return MaterialPageRoute(
          builder: (_) => NavigationPage(),
        );
      case AppRoutes.dashboard:
        return MaterialPageRoute(
          builder: (_) => const NavigationPage(initialPageTitle: 'Dashboard'),
        );
      case AppRoutes.managePromoter:
        return MaterialPageRoute(
          builder: (_) =>
              const NavigationPage(initialPageTitle: 'Manage Promoters'),
        );
      case AppRoutes.promoterDetails:
        final promoter = settings.arguments as PromoterObject;
        return MaterialPageRoute(
          builder: (_) => PromoterDetailsPage(
            promoter: promoter,
          ),
        );
      case AppRoutes.manageUser:
        return MaterialPageRoute(
          builder: (_) => const NavigationPage(initialPageTitle: 'Manage User'),
        );
      case AppRoutes.userDetails:
        final user = settings.arguments as User;
        final onRemoveUser = settings.arguments as VoidCallback;
        return MaterialPageRoute(
          builder: (_) => UserDetailsPage(
            user: user,
            onRemoveUser: onRemoveUser,
          ),
        );
      case AppRoutes.transaction:
        return MaterialPageRoute(
          builder: (_) => const NavigationPage(initialPageTitle: 'Transaction'),
        );
      case AppRoutes.wallet:
        return MaterialPageRoute(
          builder: (_) => const NavigationPage(initialPageTitle: 'Wallet'),
        );
      case AppRoutes.settlement:
        return MaterialPageRoute(
          builder: (_) => const NavigationPage(initialPageTitle: 'Settlements'),
        );
      case AppRoutes.helpdesk:
        return MaterialPageRoute(
          builder: (_) => HelpDeskPage(),
        );
      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const NavigationPage(initialPageTitle: 'Profile'),
        );
      case AppRoutes.editProfile:
        return MaterialPageRoute(
          builder: (_) => EditProfilePage(),
        );
      case AppRoutes.privacyPolicy:
        return MaterialPageRoute(
          builder: (_) => const PromoterPrivacyPolicyPage(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
        );
    }
  }
}
