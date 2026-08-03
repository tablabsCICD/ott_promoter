import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/data/models/response/promoter_version_control_response.dart';

enum PromoterAppPlatform { android, ios }

class AppUpdateDecision {
  final String latestVersion;
  final bool isMandatory;

  const AppUpdateDecision({
    required this.latestVersion,
    required this.isMandatory,
  });
}

class AppVersionProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  PromoterVersionControlResponse? _latestVersionControl;

  bool get isLoading => _isLoading;
  String? get error => _error;
  PromoterVersionControlResponse? get latestVersionControl =>
      _latestVersionControl;

  Future<PromoterVersionControlResponse?> createVersionControl({
    required PromoterAppPlatform platform,
    required String version,
  }) async {
    final apiUrl = platform == PromoterAppPlatform.android
        ? ApiConstant.promoterAndroidVersionControl
        : ApiConstant.promoterIosVersionControl;

    final response = await ApiHelper().postApiWithBody(
      apiUrl,
      {"version": version},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return PromoterVersionControlResponse.fromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    }
    return null;
  }

  Future<PromoterVersionControlResponse?> fetchLatestVersionControl({
    required PromoterAppPlatform platform,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final apiUrl = platform == PromoterAppPlatform.android
          ? ApiConstant.latestPromoterAndroidVersionControl
          : ApiConstant.latestPromoterIosVersionControl;
      final response = await ApiHelper().getApi(apiUrl);
      final decodedBody = json.decode(response.body);
      final responseBody = _responseMap(decodedBody);

      if (response.statusCode == 200 && responseBody != null) {
        _latestVersionControl =
            PromoterVersionControlResponse.fromJson(responseBody);
        return _latestVersionControl;
      }

      _latestVersionControl = null;
      _error = (responseBody?["message"] as String?) ??
          "Failed to fetch latest app version (${response.statusCode}).";
      debugPrint(_error);
      return null;
    } catch (error) {
      _latestVersionControl = null;
      _error = "Failed to fetch latest app version: $error";
      debugPrint(_error);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<PromoterVersionControlResponse>> fetchVersionControlList({
    required PromoterAppPlatform platform,
    int page = 0,
    int size = 10,
  }) async {
    final apiUrl = platform == PromoterAppPlatform.android
        ? ApiConstant.promoterAndroidVersionControlList(page, size)
        : ApiConstant.promoterIosVersionControlList(page, size);
    final response = await ApiHelper().getApi(apiUrl);

    if (response.statusCode == 200) {
      return PromoterVersionControlResponse.listFromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    }
    return [];
  }

  Future<AppUpdateDecision?> checkForUpdate({
    required PromoterAppPlatform platform,
    required String currentVersion,
  }) async {
    final latest = await fetchLatestVersionControl(platform: platform);
    final latestVersion = latest?.version?.trim();
    if (latestVersion == null || latestVersion.trim().isEmpty) {
      return null;
    }
    if (compareVersions(latestVersion, currentVersion) <= 0) {
      return null;
    }
    return AppUpdateDecision(
      latestVersion: latestVersion,
      isMandatory: latest!.isMandatory,
    );
  }

  static int compareVersions(String first, String second) {
    final firstParts = _versionParts(first);
    final secondParts = _versionParts(second);
    final maxLength = firstParts.length > secondParts.length
        ? firstParts.length
        : secondParts.length;

    for (var index = 0; index < maxLength; index++) {
      final firstPart = index < firstParts.length ? firstParts[index] : 0;
      final secondPart = index < secondParts.length ? secondParts[index] : 0;
      if (firstPart != secondPart) {
        return firstPart.compareTo(secondPart);
      }
    }
    return 0;
  }

  static List<int> _versionParts(String version) {
    final versionName = version.split("+").first;
    return versionName
        .split(".")
        .map((part) => int.tryParse(part.replaceAll(RegExp(r"[^0-9]"), "")))
        .map((part) => part ?? 0)
        .toList();
  }

  static Map<String, dynamic>? _responseMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is Map) return Map<String, dynamic>.from(first);
    }
    return null;
  }
}
