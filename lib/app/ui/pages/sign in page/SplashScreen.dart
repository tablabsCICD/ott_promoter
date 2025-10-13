import 'dart:async';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';

// ignore: must_be_immutable
class SplashScreen extends StatefulWidget {
  bool isLoggedIn;

  SplashScreen({super.key, required this.isLoggedIn});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () async {
      final localSharePreferences = LocalSharePreferences();
      final user = await localSharePreferences.getUser();
      Navigator.pushReplacementNamed(
        context,
        (widget.isLoggedIn && user != null)
            ? AppRoutes.navigation
            : AppRoutes.login,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 100,
            ),
            Hero(
              tag: "logo",
              child: Image.asset(
                ImageConstant.logo,
                width: ResponsiveWidget.isMobile(context) ? 250 : 400,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(
              height: ResponsiveWidget.isMobile(context) ? 150 : 10,
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                'Discover, Watch & Collect the Latest Movies & TV',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: ResponsiveWidget.isMobile(context) ? 15 : 20,
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
