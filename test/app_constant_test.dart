import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';

void main() {
  test('promoter privacy policy uses the requested web route', () {
    expect(AppRoutes.privacyPolicy, '/privacypolicy.html');
  });
}
