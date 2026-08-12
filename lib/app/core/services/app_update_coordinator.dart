import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:promoter_ott/app/core/constant/app_constant.dart';
import 'package:promoter_ott/app/provider/app_version_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateCoordinator extends StatefulWidget {
  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  const AppUpdateCoordinator({
    super.key,
    required this.child,
    required this.navigatorKey,
  });

  @override
  State<AppUpdateCoordinator> createState() => _AppUpdateCoordinatorState();
}

class _AppUpdateCoordinatorState extends State<AppUpdateCoordinator>
    with WidgetsBindingObserver {
  static const _startupDelay = Duration(seconds: 3);
  static const _resumeCheckInterval = Duration(hours: 6);

  bool _dialogShownThisSession = false;
  bool _checkInProgress = false;
  DateTime? _lastCheckAt;
  Timer? _startupTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startupTimer = Timer(_startupDelay, _checkForUpdate);
  }

  @override
  void dispose() {
    _startupTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _dialogShownThisSession) return;
    final lastCheckAt = _lastCheckAt;
    if (lastCheckAt == null ||
        DateTime.now().difference(lastCheckAt) >= _resumeCheckInterval) {
      _checkForUpdate();
    }
  }

  PromoterAppPlatform? get _platform {
    if (kIsWeb) return null;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return PromoterAppPlatform.android;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return PromoterAppPlatform.ios;
    }
    return null;
  }

  Future<void> _checkForUpdate() async {
    final platform = _platform;
    if (!mounted ||
        platform == null ||
        _checkInProgress ||
        _dialogShownThisSession) {
      return;
    }

    _checkInProgress = true;
    _lastCheckAt = DateTime.now();
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (!mounted) return;
      final decision = await context.read<AppVersionProvider>().checkForUpdate(
            platform: platform,
            currentVersion: packageInfo.version,
          );
      if (!mounted || decision == null || _dialogShownThisSession) return;

      final dialogContext = widget.navigatorKey.currentContext;
      if (dialogContext == null || !dialogContext.mounted) return;
      _dialogShownThisSession = true;
      await _showUpdateDialog(
        dialogContext,
        decision,
        platform,
        packageInfo.packageName,
      );
    } catch (error, stackTrace) {
      debugPrint("App version check failed: $error");
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _checkInProgress = false;
    }
  }

  Future<void> _showUpdateDialog(
    BuildContext context,
    AppUpdateDecision decision,
    PromoterAppPlatform platform,
    String packageName,
  ) {
    return showDialog<void>(
      context: context,
      barrierDismissible: !decision.isMandatory,
      builder: (dialogContext) => PopScope(
        canPop: !decision.isMandatory,
        child: AlertDialog(
          icon: const Icon(Icons.system_update_alt_rounded, size: 36),
          title: const Text("Update Available"),
          content: const Text(
            "A new version of the Promoter Portal is available with "
            "improvements, bug fixes, and new features. Please update the "
            "app for the best experience.",
          ),
          actions: [
            if (!decision.isMandatory)
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text("Later"),
              ),
            FilledButton(
              onPressed: () async {
                if (!decision.isMandatory) {
                  Navigator.of(dialogContext).pop();
                }
                await _openStoreListing(platform, packageName);
              },
              child: const Text("Update Now"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openStoreListing(
    PromoterAppPlatform platform,
    String packageName,
  ) async {
    try {
      if (platform == PromoterAppPlatform.android) {
        final appUri = Uri(
          scheme: "market",
          host: "details",
          queryParameters: {"id": packageName},
        );
        if (await launchUrl(appUri, mode: LaunchMode.externalApplication)) {
          return;
        }
        final webUri = Uri.https(
          "play.google.com",
          "/store/apps/details",
          {"id": packageName},
        );
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } else {
        final storeUri = Uri.parse(AppConstant.appStoreLink);
        if (await launchUrl(storeUri, mode: LaunchMode.externalApplication)) {
          return;
        }
        await launchUrl(
          Uri.parse(AppConstant.webAppLink),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (error, stackTrace) {
      debugPrint("Could not open the app store: $error");
      debugPrintStack(stackTrace: stackTrace);
      if (platform == PromoterAppPlatform.android) {
        final webUri = Uri.https(
          "play.google.com",
          "/store/apps/details",
          {"id": packageName},
        );
        try {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        } catch (fallbackError) {
          debugPrint("Could not open Play Store web fallback: $fallbackError");
        }
      } else {
        try {
          await launchUrl(
            Uri.parse(AppConstant.webAppLink),
            mode: LaunchMode.externalApplication,
          );
        } catch (fallbackError) {
          debugPrint("Could not open App Store web fallback: $fallbackError");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
