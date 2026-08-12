import 'dart:async';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class SplashScreen extends StatefulWidget {
  bool isLoggedIn;

  SplashScreen({super.key, required this.isLoggedIn});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _redirectTimer;

  @override
  void initState() {
    super.initState();
    _redirectTimer = Timer(const Duration(seconds: 2), () async {
      if (!mounted) return;
      final localSharePreferences = LocalSharePreferences();
      final user = await localSharePreferences.getUser();
      if (!mounted) return;
      if (widget.isLoggedIn && user != null) {
        await Provider.of<UserProvider>(context, listen: false)
            .loadUserFromStorage();
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        (widget.isLoggedIn && user != null)
            ? AppRoutes.navigation
            : AppRoutes.login,
      );
    });
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.primaryColor,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ResponsiveWidget.isMobile(context)
                ? Hero(
                    tag: 'logo',
                    child: Image.asset(
                      ImageConstant.fullScreenLogo,
                      fit: BoxFit.cover,
                    ),
                  )
                : Hero(
                    tag: 'logo',
                    child: Image.asset(
                      ImageConstant.webFullScreenLogo,
                      fit: BoxFit.cover,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
