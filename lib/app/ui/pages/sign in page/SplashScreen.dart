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
    final size = MediaQuery.of(context).size;

    /// Responsive logo size
    double logoSize;
    if (ResponsiveWidget.isMobile(context)) {
      logoSize = size.width * 0.62;
    } else if (ResponsiveWidget.isTablet(context)) {
      logoSize = size.width * 0.38;
    } else {
      logoSize = size.width * 0.28;
    }

    /// Responsive text size
    double textSize;
    if (ResponsiveWidget.isMobile(context)) {
      textSize = 16;
    } else if (ResponsiveWidget.isTablet(context)) {
      textSize = 20;
    } else {
      textSize = 22;
    }

    return Scaffold(
      backgroundColor: theme.primaryColor,
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              const Spacer(flex: 3),

              /// Logo
              Hero(
                tag: 'logo',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(logoSize),
                  child: Image.asset(
                    ImageConstant.logo,
                    width: logoSize,
                    height: logoSize,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),

              /// Tagline
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Watch First Day First Show',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: textSize,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),

              const Spacer(flex: 4),
            ],
          ),
        ),
      ),
    );
  }
}
