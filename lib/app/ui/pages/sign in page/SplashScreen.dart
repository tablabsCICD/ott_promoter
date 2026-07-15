import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/constant/app_constant.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/app_version_provider.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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
      if (!mounted) return;
      final updateHandled = await _checkForAppUpdate();
      if (!mounted || !updateHandled) return;

      final localSharePreferences = LocalSharePreferences();
      final user = await localSharePreferences.getUser();
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        (widget.isLoggedIn && user != null)
            ? AppRoutes.navigation
            : AppRoutes.login,
      );
    });
  }

  Future<bool> _checkForAppUpdate() async {
    final platform = _currentPlatform;
    if (platform == null) return true;

    final hasUpdate = await context.read<AppVersionProvider>().isUpdateAvailable(
          platform: platform,
        );
    if (!mounted || !hasUpdate) return true;

    final shouldUpdate = await _showUpdateDialog();
    if (shouldUpdate != true) return true;

    await _openUpdateLink(platform);
    return false;
  }

  PromoterAppPlatform? get _currentPlatform {
    if (kIsWeb) return null;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return PromoterAppPlatform.android;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return PromoterAppPlatform.ios;
    }
    return null;
  }

  Future<bool?> _showUpdateDialog() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final latestVersion =
            context.read<AppVersionProvider>().latestVersionControl?.version;

        return AlertDialog(
          title: const Text("Update available"),
          content: Text(
            latestVersion == null
                ? "A new version of Filmytell Partner is available."
                : "Version $latestVersion is available. Please update for the latest improvements.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Later"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openUpdateLink(PromoterAppPlatform platform) async {
    final url = platform == PromoterAppPlatform.android
        ? AppConstant.playStoreLink
        : AppConstant.appStoreLink;
    final fallbackUrl = platform == PromoterAppPlatform.ios
        ? AppConstant.webAppLink
        : AppConstant.playStoreLink;

    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && fallbackUrl != url) {
      await launchUrl(
        Uri.parse(fallbackUrl),
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.primaryColor,
      body: SafeArea(
          child: Stack(fit: StackFit.expand, children: [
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
        /* Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Text(
              'Watch First Day First Show',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: textSize,
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                shadows: const [
                  Shadow(
                    blurRadius: 8,
                    color: Colors.black54,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ), */
      ])),
    );
  }
}
