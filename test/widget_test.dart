import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/storage/preferences_service.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp(isLoggedIn: false));
  });

  testWidgets('builds the logged-out app shell', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = SharedPreferencesService(
      await SharedPreferences.getInstance(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(preferences: preferences),
        child: const MyApp(isLoggedIn: false),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
