import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/ui/pages/profile page/component/show_qr.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
// The fake replaces the native share sheet while exercising the real QR capture.
// ignore: depend_on_referenced_packages
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

class FakeShare extends SharePlatform {
  final called = Completer<void>();
  Rect? origin;
  Uint8List? png;
  String? message;

  @override
  Future<ShareResult> shareXFiles(List<XFile> files,
      {String? subject,
      String? text,
      Rect? sharePositionOrigin,
      List<String>? fileNameOverrides}) async {
    origin = sharePositionOrigin;
    png = await files.single.readAsBytes();
    message = text;
    called.complete();
    return const ShareResult('', ShareResultStatus.dismissed);
  }
}

class FakePicker extends FilePicker {
  final called = Completer<void>();
  Uint8List? png;
  String? name;
  String? result;

  @override
  Future<String?> saveFile(
      {String? dialogTitle,
      String? fileName,
      String? initialDirectory,
      FileType type = FileType.any,
      List<String>? allowedExtensions,
      Uint8List? bytes,
      bool lockParentWindow = false}) async {
    png = bytes;
    name = fileName;
    called.complete();
    return result;
  }
}

void main() {
  late FakeShare share;
  late FakePicker picker;
  late SharePlatform previousShare;

  setUp(() {
    previousShare = SharePlatform.instance;
    share = FakeShare();
    picker = FakePicker();
    SharePlatform.instance = share;
    FilePicker.platform = picker;
  });
  tearDown(() {
    SharePlatform.instance = previousShare;
  });

  Future<void> openQr(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Builder(
      builder: (context) => TextButton(
        onPressed: () => ShowReferralQr.show(
            context, User(firstName: 'Test', refferCode: 'QR123')),
        child: const Text('Open QR'),
      ),
    ))));
    await tester.tap(find.text('Open QR'));
    await tester.pumpAndSettle();
  }

  Future<void> export(
      WidgetTester tester, String action, Completer<void> called) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(action));
      await tester.pump();
      await called.future.timeout(const Duration(seconds: 10));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('Share exports PNG and link with a valid iOS anchor',
      (tester) async {
    await openQr(tester);
    await export(tester, 'Share', share.called);
    expect(share.png!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(share.message, contains('referralCode=QR123'));
    expect(share.origin!.isEmpty, isFalse);
    expect(const Rect.fromLTWH(0, 0, 800, 600).contains(share.origin!.center),
        isTrue);
    expect(picker.called.isCompleted, isFalse);
    expect(find.text('QR code saved to Files.'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Save QR exports PNG to Files and allows cancellation',
      (tester) async {
    await openQr(tester);
    await export(tester, 'Save QR', picker.called);
    expect(picker.png!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(picker.name, 'filmytell_referral_qr.png');
    expect(share.called.isCompleted, isFalse);
    expect(find.text('QR code saved to Files.'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Save QR confirms a completed export', (tester) async {
    picker.result = '/Files/filmytell_referral_qr.png';
    await openQr(tester);
    await export(tester, 'Save QR', picker.called);
    expect(find.text('QR code saved to Files.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
