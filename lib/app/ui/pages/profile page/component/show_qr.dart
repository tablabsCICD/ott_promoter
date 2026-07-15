// ignore_for_file: deprecated_member_use

import 'dart:typed_data';
import 'dart:ui' as ui;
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
  static final GlobalKey _qrKey = GlobalKey();
  static bool _isSharing = false;

  static Future<void> _shareQr(
      BuildContext context, String referralCode) async {
    if (_isSharing) return;
    _isSharing = true;
    try {
      final renderObject = _qrKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('QR image is not ready');
      }

      final ui.Image image = await renderObject.toImage(pixelRatio: 3);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) throw StateError('Unable to create QR image');

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final qrFile = XFile.fromData(
        pngBytes,
        mimeType: 'image/png',
        name: 'filmytell_referral_qr.png',
      );

      await Share.shareXFiles(
        [qrFile],
        text: '*Filmytell* - Stream. Discover. Enjoy.\n\n'
            '*Referral Code:* $referralCode',
        subject: 'Filmytell referral QR',
        fileNameOverrides: const ['filmytell_referral_qr.png'],
      );
    } catch (e) {
      CustomToast.show(
        context,
        "Unable to share QR. Please try again.",
        isSuccess: false,
      );
    } finally {
      _isSharing = false;
    }
  }

  static void show(BuildContext context, User? user) {
    final theme = Theme.of(context);

    final referralCode = user?.refferCode ?? "NA";
    final qrData = "https://filmytell.com/ottAdmin/#/splash?ref=$referralCode";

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
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              /// Header
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(
                  height: 30,
                  width: 30,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(ImageConstant.logo),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  "${user?.firstName ?? ""} ${user?.lastName ?? ""}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.canvasColor,
                  ),
                ),
              ]),

              const SizedBox(height: 20),

              /// QR
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: RepaintBoundary(
                  key: _qrKey,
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
                          data: qrData,
                          version: QrVersions.auto,
                          size: 220,
                          backgroundColor: Colors.white,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Referral Code: $referralCode',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                referralCode,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.primaryColor,
                ),
              ),

              const SizedBox(height: 20),

              /// Actions
              Row(children: [
                GestureDetector(
                  onTap: () async {
                    Clipboard.setData(ClipboardData(text: referralCode));
                    CustomToast.show(context, "Refer code copied");

                    await _shareQr(context, referralCode);
                  },
                  child: Column(children: [
                    Icon(Icons.share,
                        color: theme.canvasColor.withOpacity(0.8)),
                    Text("Share",
                        style: TextStyle(
                            fontSize: 10,
                            color: theme.canvasColor.withOpacity(0.8))),
                  ]),
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: () => _shareQr(context, referralCode),
                  child: Column(children: [
                    Icon(Icons.download,
                        color: theme.canvasColor.withOpacity(0.8)),
                    Text("Download",
                        style: TextStyle(
                            fontSize: 10,
                            color: theme.canvasColor.withOpacity(0.8))),
                  ]),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Close",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ])
            ]),
          ),
        ),
      ),
    );
  }
}
