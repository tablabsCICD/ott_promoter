import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/services/app_update_coordinator.dart';
import 'package:promoter_ott/app/provider/app_version_provider.dart';
import 'package:promoter_ott/data/models/response/promoter_version_control_response.dart';

void main() {
  test("update coordinator remains available as the app-level gate", () {
    expect(AppUpdateCoordinator, isA<Type>());
  });

  group("version comparison", () {
    test("handles multi-digit version segments", () {
      expect(AppVersionProvider.compareVersions("1.2.10", "1.2.9"), isPositive);
      expect(AppVersionProvider.compareVersions("1.10.0", "1.9.99"), isPositive);
    });

    test("treats omitted trailing zeroes as equal", () {
      expect(AppVersionProvider.compareVersions("1.2", "1.2.0"), 0);
    });

    test("ignores build metadata", () {
      expect(AppVersionProvider.compareVersions("1.2.3+10", "1.2.3+9"), 0);
    });
  });

  group("version-control response", () {
    test("parses a nested optional update", () {
      final response = PromoterVersionControlResponse.fromJson({
        "data": {"id": 4, "version": "1.2.10", "isMandatory": false},
      });

      expect(response.version, "1.2.10");
      expect(response.isMandatory, isFalse);
    });

    test("parses backward-compatible force-update fields", () {
      expect(
        PromoterVersionControlResponse.fromJson({
          "data": {"version": "2.0.0", "forceUpdate": true},
        }).isMandatory,
        isTrue,
      );
      expect(
        PromoterVersionControlResponse.fromJson({
          "version": "2.0.0",
          "updateType": "MANDATORY",
        }).isMandatory,
        isTrue,
      );
      expect(
        PromoterVersionControlResponse.fromJson({
          "data": {"version": "2.0.0"},
          "mandatory": true,
        }).isMandatory,
        isTrue,
      );
    });
  });
}
