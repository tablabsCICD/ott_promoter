import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/data/models/response/latest_access_control_response.dart';

class AccessControlProvider extends ChangeNotifier {
  static const String nationalLevelPromoter = "National Level Promoter";
  static const String stateLevelPromoter = "State Level Promoter";
  static const String districtLevelPromoter = "District Level Promoter";
  static const String talukaLevelPromoter = "Taluka Level Promoter";

  bool _isLoading = false;
  String? _error;
  AccessControl? _accessControl;
  String? _resolvedPromoterLevel;

  bool get isLoading => _isLoading;
  String? get error => _error;
  AccessControl? get accessControl => _accessControl;
  String? get resolvedPromoterLevel => _resolvedPromoterLevel;

  bool get hasAccessControl => _accessControl != null;

  // access controlls
  bool get canAddUsers => (_accessControl?.addUser ?? false);
  bool get canManageUsers => (_accessControl?.manageUser ?? false);

  bool get canAddPromoters =>
      (_accessControl?.addPromoter ?? false) ||
      (_accessControl?.managePromoter ?? false);
  bool get canManagePromoters => (_accessControl?.managePromoter ?? false);
  bool get canApprovePromoters => _accessControl?.approvePromoter ?? false;

  bool get canManageMediaHouse => _accessControl?.manageMediaHouse ?? false;
  bool get canManageContent => _accessControl?.manageContent ?? false;

  bool get canManageTrasaction => _accessControl?.manageTrasaction ?? false;
  bool get canManageHelpDesk =>
      (_accessControl?.manageHelpDesk ?? false) ||
      (_accessControl?.helpDesk ?? false);

  Future<bool> fetchLatestByPromoterLevel(String promoterLevel) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final promoterAccessLevel = promoterLevel.toLowerCase() == "national"
        ? "National Level Promoter"
        : promoterLevel.toLowerCase() == "state"
            ? "State Level Promoter"
            : promoterLevel.toLowerCase() == "district"
                ? "District Level Promoter"
                : "Taluka Level Promoter";
    // somewhere print all 8 9 accesses and check whether changes on changing promoter or not
    try {
      final apiUrl =
          ApiConstant.latestAccessControlByPromoterLevel(promoterAccessLevel);
      final response = await ApiHelper().getApi(apiUrl);
      final responseBody = json.decode(response.body) as Map<String, dynamic>;
      log("Access Control========== $apiUrl");
      if (response.statusCode == 200) {
        log("Access Control========== in 200");

        final parsed = LatestAccessControlResponse.fromJson(responseBody);
        if (parsed.success != false && parsed.data?.accessControl != null) {
          _accessControl = parsed.data!.accessControl!;
          _error = null;
          return true;
        }
        _accessControl = null;
        _error = parsed.message ?? "No access-control data found.";
        return false;
      }

      _accessControl = null;
      _error = (responseBody["message"] as String?) ??
          "Failed to fetch access-control data (${response.statusCode}).";
      return false;
    } catch (e) {
      _accessControl = null;
      _error = "Failed to fetch access-control data: $e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
