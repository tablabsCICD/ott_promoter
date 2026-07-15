import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/constant/app_constant.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/network/legal_document_service.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/access_control_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/ui/pages/document_page/documentpage.dart';
import 'package:promoter_ott/app/ui/pages/help%20support%20page/HelpSupportPage.dart';
import 'package:promoter_ott/app/ui/pages/legal_document_page/LegalDocumentViewer.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/component/about_filmytell_dialog.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/component/show_qr.dart';
import 'package:promoter_ott/app/ui/pages/promoter_summary_listpage.dart/promoter_summary_list.dart';
import 'package:promoter_ott/app/ui/pages/notification%20page/NotificationPage.dart';
import 'package:promoter_ott/app/ui/pages/profile%20page/component/EditProfilePage.dart';
import 'package:promoter_ott/app/ui/pages/settlement_page/SettlementPage.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:share_plus/share_plus.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _openingLegalDocument = false;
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final selectedThemeData = themeProvider.getTheme;

    return Scaffold(
      body: Consumer2<UserProvider, PromoterProvider>(
        builder: (context, userProvider, promoterProvider, child) {
          return SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  /// ================= HEADER =================
                  Container(
                    width: ResponsiveWidget.isMobile(context)
                        ? double.infinity
                        : 500,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: ResponsiveWidget.isDesktop(context)
                          ? BorderRadius.circular(60)
                          : const BorderRadius.only(
                              bottomLeft: Radius.circular(70),
                              bottomRight: Radius.circular(70),
                            ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        Hero(
                          tag: "profile",
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: selectedThemeData.cardColor,
                            backgroundImage:
                                userProvider.userObj.profilePhoto!.isNotEmpty
                                    ? NetworkImage(
                                        userProvider.userObj.profilePhoto!)
                                    : AssetImage(ImageConstant.profile)
                                        as ImageProvider,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${promoterProvider.currentLevel.toString().split('.').last} Promoter',
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          "${userProvider.userObj.firstName} ${userProvider.userObj.lastName}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          userProvider.userObj.emailId ?? '',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          userProvider.userObj.mobileNumber ?? '',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EditProfilePage(),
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

                  /// ================= PROMOTER FEATURES =================
                  profileCard(
                    "Features",
                    [
                      ProfileOption(
                        icon: Icons.transform_sharp,
                        title: "Settlements",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SettlementPage(),
                          ),
                        ),
                      ),
                      ProfileOption(
                        icon: Icons.group,
                        title: "Promoter Summary Requests",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PromoterSummaryList(),
                          ),
                        ),
                      ),
                      ProfileOption(
                        icon: Icons.document_scanner_outlined,
                        title: "Documents",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DocumentsPage(),
                          ),
                        ),
                      ),
                      ProfileOption(
                        icon: Icons.notifications,
                        title: "Notifications",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationPage(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  /// ================= REFER =================
                  profileCard(
                    "Referral",
                    [
                      ProfileOption(
                        icon: Icons.share,
                        title: "Refer - ${userProvider.userObject.refferCode}",
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(
                              text: userProvider.userObject.refferCode ?? "NA",
                            ),
                          );

                          CustomToast.show(
                              context, 'Refer code copied to clipboard');

                          Share.share(
                            '*Filmytell* – Stream. Discover. Enjoy.\n\n'
                            '*Download Now:* https://filmytell.app.link/download\n\n'
                            '*Referral Code:* ${userProvider.userObject.refferCode}\n'
                            'Use this code to unlock exclusive rewards!',
                          );
                        },
                      ),
                      ProfileOption(
                        icon: Icons.qr_code_rounded,
                        title: "QR Code",
                        onTap: () {
                          ShowReferralQr.show(context, userProvider.userObject);
                        },
                      ),
                    ],
                  ),

                  /// ================= Feedback & Information =================
                  profileCard(
                    "Feedback & Information",
                    [
                      ProfileOption(
                        icon: Icons.support_agent_sharp,
                        title: "Help",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const HelpSupportPage()),
                        ),
                      ),
                      ProfileOption(
                        icon: Icons.shield_outlined,
                        title: "Privacy Policy",
                        onTap: () => _openLegalDocument(
                          LegalDocumentType.privacyPolicy,
                        ),
                      ),
                      ProfileOption(
                        icon: Icons.description_outlined,
                        title: "Terms & Conditions",
                        onTap: () => _openLegalDocument(
                          LegalDocumentType.termsAndConditions,
                        ),
                      ),
                      ProfileOption(
                        icon: Icons.info,
                        title: "About Filmytell",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AboutFilmytellScreen(),
                            ),
                          );
                        },
                      ),
                      ProfileOption(
                        icon: Icons.star,
                        title: "Rate Us",
                        onTap: _openRateUs,
                      ),
                    ],
                  ),

                  /// ================= LOGOUT =================
                  profileCard(
                    "",
                    [
                      ProfileOption(
                        icon: Icons.logout,
                        title: "Logout",
                        onTap: () => _showCupertinoDialog(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 150),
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
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openRateUs() async {
    try {
      bool launched = false;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final marketUri =
            Uri.parse('market://details?id=com.filmytell.partner');
        launched = await launchUrl(
          marketUri,
          mode: LaunchMode.externalApplication,
        );
      }

      if (!launched) {
        launched = await launchUrl(
          Uri.parse(AppConstant.playStoreLink),
          mode: LaunchMode.externalApplication,
        );
      }

      if (!launched && mounted) {
        CustomToast.show(
          context,
          'Unable to open rating page right now.',
          isSuccess: false,
        );
      }
    } catch (error) {
      if (!mounted) return;
      CustomToast.show(
        context,
        'Unable to open rating page right now.',
        isSuccess: false,
      );
    }
  }

  Future<void> _openLegalDocument(LegalDocumentType type) async {
    if (_openingLegalDocument) return;

    if (!kIsWeb) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LegalDocumentViewer(documentType: type),
        ),
      );
      return;
    }

    setState(() => _openingLegalDocument = true);
    try {
      final urls = await LegalDocumentService().getLegalDocumentUrls();
      final rawUrl = type == LegalDocumentType.privacyPolicy
          ? urls.privacyPolicyUrl
          : urls.termsAndConditionsUrl;
      final uri = Uri.tryParse(rawUrl);
      if (uri == null ||
          (uri.scheme != 'https' && uri.scheme != 'http') ||
          uri.host.isEmpty) {
        throw const LegalDocumentException('Document is currently unavailable.');
      }

      final viewerUri = uri.replace(
        fragment: 'toolbar=0&navpanes=0&scrollbar=1',
      );
      final opened = await launchUrl(
        viewerUri,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: '_blank',
      );
      if (!opened) {
        throw const LegalDocumentException(
          'Unable to open this document. Please try again.',
        );
      }
    } catch (error) {
      if (!mounted) return;
      CustomToast.show(
        context,
        error is LegalDocumentException
            ? error.message
            : 'Unable to load legal documents. Please try again.',
        isSuccess: false,
      );
    } finally {
      if (mounted) setState(() => _openingLegalDocument = false);
    }
  }

  /// ================= PROFILE CARD (Same as User UI) =================
  Widget profileCard(String title, List<Widget> children) {
    final theme = Theme.of(context);

    return SizedBox(
      width: ResponsiveWidget.isMobile(context) ? double.infinity : 600,
      child: Card(
        color: theme.cardColor,
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    title,
                    style: TextStyle(
                      color: theme.canvasColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  /// ================= LOGOUT DIALOG =================
  void _showCupertinoDialog(BuildContext context) {
    final theme = Theme.of(context);

    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Are you sure you want Logout?'),
        actions: [
          CupertinoDialogAction(
            textStyle: TextStyle(color: theme.canvasColor),
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            textStyle: TextStyle(color: theme.primaryColor),
            child: const Text('Logout'),
            onPressed: () async {
              Navigator.pop(context);

              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('isLoggedIn');

              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }
}

///////////////////////////// Profile Option Widget /////////////////////////////
class ProfileOption extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: ResponsiveWidget.isMobile(context) ? double.infinity : 600,
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: theme.primaryColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: theme.canvasColor,
            fontWeight: FontWeight.normal,
            fontSize: 14,
          ),
        ),
        subtitle: balance != null
            ? Text(
                '₹ $balance',
                style: TextStyle(
                  color: theme.canvasColor.withOpacity(0.6),
                  fontSize: 12,
                ),
              )
            : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
