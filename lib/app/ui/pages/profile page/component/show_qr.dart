// ignore_for_file: deprecated_member_use

import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class ShowReferralQr {
  static bool _isSharing = false;

  static String buildReferralLink(User? user) {
    if (user?.referralLink != null && user!.referralLink!.trim().isNotEmpty) {
      return user.referralLink!.trim();
    }
    final code = user?.refferCode?.trim() ?? '';
    if (code.isEmpty) return '';
    return 'https://filmytell.com/register?referralCode=${Uri.encodeComponent(code)}';
  }

  static String buildShareMessage(User? user) {
    final code = user?.refferCode?.trim() ?? '';
    final link = buildReferralLink(user);
    if (code.isEmpty) return 'Join Filmytell!';
    return 'Join Filmytell using my referral code $code: $link';
  }

  static Future<void> _exportQr(
    BuildContext context,
    User? user,
    GlobalKey qrKey, {
    required bool save,
  }) async {
    if (_isSharing) return;
    _isSharing = true;
    try {
      final box = context.findRenderObject() as RenderBox;
      final shareOrigin = box.localToGlobal(Offset.zero) & box.size;
      // Wait for the QR to finish painting before capturing its pixels.
      await WidgetsBinding.instance.endOfFrame;
      final renderObject = qrKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('QR image is not ready');
      }

      final ui.Image image = await renderObject.toImage(pixelRatio: 3);
      late final ByteData? byteData;
      try {
        byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
      if (byteData == null) throw StateError('Unable to create QR image');
      if (!context.mounted) return;

      final pngBytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      const fileName = 'filmytell_referral_qr.png';
      if (save && !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final path = await FilePicker.platform.saveFile(
          dialogTitle: 'Save QR',
          fileName: fileName,
          type: FileType.custom,
          allowedExtensions: ['png'],
          bytes: pngBytes,
        );
        if (path != null && context.mounted) {
          CustomToast.show(context, 'QR code saved to Files.', isSuccess: true);
        }
      } else {
        await Share.shareXFiles(
          [XFile.fromData(pngBytes, mimeType: 'image/png', name: fileName)],
          text: buildShareMessage(user),
          subject: 'Filmytell referral QR',
          fileNameOverrides: const [fileName],
          sharePositionOrigin: shareOrigin,
        );
      }
    } catch (e, stack) {
      debugPrint('QR export failed: $e\n$stack');
      if (context.mounted) {
        CustomToast.show(
          context,
          save
              ? 'Unable to save QR code. Please try again.'
              : 'Unable to share QR code. Please try again.',
          isSuccess: false,
        );
      }
    } finally {
      _isSharing = false;
    }
  }

  static void show(BuildContext context, User? user) {
    final theme = Theme.of(context);
    final qrKey = GlobalKey();

    final referralCode = (user?.refferCode ?? '').trim();
    final referralLink = buildReferralLink(user);
    final hasReferralCode = referralCode.isNotEmpty;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth:
                ResponsiveWidget.isMobile(context) ? double.infinity : 450,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 30,
                      width: 30,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(ImageConstant.logo),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${user?.firstName ?? ''} ${user?.lastName ?? ''}'
                            .trim(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.canvasColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                if (!hasReferralCode) ...[
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Icon(Icons.qr_code_2_outlined,
                            size: 64, color: theme.disabledColor),
                        const SizedBox(height: 12),
                        Text(
                          'No Referral Code Available',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: theme.canvasColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your account does not have an active referral code assigned.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.canvasColor.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  /// QR Container
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: RepaintBoundary(
                      key: qrKey,
                      child: Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Filmytell',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            QrImageView(
                              data: referralLink,
                              version: QrVersions.auto,
                              size: 200,
                              backgroundColor: Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Code: $referralCode',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SelectableText(
                    referralLink,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.canvasColor.withValues(alpha: 0.75),
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// Actions
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: referralCode));
                          CustomToast.show(context, 'Referral code copied!',
                              isSuccess: true);
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('Copy Code'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: referralLink));
                          CustomToast.show(context, 'Referral link copied!',
                              isSuccess: true);
                        },
                        icon: const Icon(Icons.link, size: 16),
                        label: const Text('Copy Link'),
                      ),
                      Builder(
                        builder: (buttonContext) => FilledButton.icon(
                          onPressed: () => _exportQr(
                            buttonContext,
                            user,
                            qrKey,
                            save: false,
                          ),
                          icon: const Icon(Icons.share, size: 16),
                          label: const Text('Share'),
                        ),
                      ),
                      Builder(
                        builder: (buttonContext) => FilledButton.icon(
                          onPressed: () => _exportQr(
                            buttonContext,
                            user,
                            qrKey,
                            save: true,
                          ),
                          icon: const Icon(Icons.download, size: 16),
                          label: const Text('Save QR'),
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
