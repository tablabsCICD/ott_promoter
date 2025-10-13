import 'dart:convert';
import 'dart:developer';
import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';

class AccessRequest {
  int? id;
  int? promoterIdRequestingAccess;
  PromoterObject? targetPromoter;
  String? status;
  int? requestedAt;
  dynamic approvedAt;
  bool? isOpened;
  String? reason;

  AccessRequest({
    this.id,
    this.promoterIdRequestingAccess,
    this.targetPromoter,
    this.status,
    this.requestedAt,
    this.approvedAt,
    this.isOpened,
    this.reason,
  });

  factory AccessRequest.fromJson(Map<String, dynamic> json) => AccessRequest(
        id: json["id"],
        promoterIdRequestingAccess: json["promoterIdRequestingAccess"],
        targetPromoter: json["targetPromoterId"] != null
            ? PromoterObject.fromJson(json["targetPromoterId"])
            : null,
        status: json["status"],
        requestedAt: json["requestedAt"],
        approvedAt: json["approvedAt"],
        isOpened: json["isOpened"],
        reason: json["reason"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "promoterIdRequestingAccess": promoterIdRequestingAccess,
        "targetPromoterId": targetPromoter?.toJson(),
        "status": status,
        "requestedAt": requestedAt,
        "approvedAt": approvedAt,
        "isOpened": isOpened,
        "reason": reason,
      };
}

class SummaryAccessProvider extends ChangeNotifier {
  List<AccessRequest> _allRequests = [];
  bool _loading = false;

  List<AccessRequest> get allRequests => _allRequests;
  bool get isLoading => _loading;

// get list of all requests send
  Future<void> getRequests() async {
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    String apiUrl = ApiConstant.requestList(promoter!.id);

    log("Fetching requests: $apiUrl");
    ApiHelper apiHelper = ApiHelper();

    _loading = true;
    notifyListeners();

    try {
      var response = await apiHelper.getApi(apiUrl);
      log("Raw response body: ${response.body}");

      if (response.statusCode == 200) {
        // decode JSON string into a map
        final Map<String, dynamic> res = jsonDecode(response.body);

        log("Fetching response message: ${res["message"]}");

        final List<dynamic> data = res["data"]["requests"] ?? [];
        _allRequests =
            data.map((item) => AccessRequest.fromJson(item)).toList();

        log("Parsed ${_allRequests.length} requests");
      } else {
        _allRequests = [];
      }
    } on io.SocketException {
      _allRequests = [];
      log("Network error: No internet connection");
    } catch (error, stackTrace) {
      debugPrint('getRequests error: $error');
      debugPrintStack(stackTrace: stackTrace);
      _allRequests = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

// request for new summary access
  Future<Map<String, dynamic>> requestAccess(
      int targetPromoter, String reason) async {
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    String apiUrl =
        ApiConstant.requestSummaryAccess(promoter!.id!, targetPromoter, reason);
    log("requestSummaryAccess URL $apiUrl");
    ApiHelper apiHelper = ApiHelper();
    try {
      var response = await apiHelper.postApi(apiUrl);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Summary access requested successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Something went wrong',
        };
      }
    } on io.SocketException {
      return {
        'success': false,
        'message': 'No internet connection. Please check your network.',
      };
    } catch (error, stackTrace) {
      debugPrint('requestSummaryAccess: $error');
      debugPrintStack(stackTrace: stackTrace);
      return {
        'success': false,
        'message': 'An error occurred: $error',
      };
    }
  }

  // mark request as opened
  Future<Map<String, dynamic>> markOpened(int requestId) async {
    String apiUrl = ApiConstant.markOpened(requestId);
    ApiHelper apiHelper = ApiHelper();

    try {
      final response = await apiHelper.putApi(apiUrl);
      if (response.statusCode == 200) {
        // optional: update local state if needed
        final reqIndex = _allRequests.indexWhere((r) => r.id == requestId);
        if (reqIndex != -1) {
          _allRequests[reqIndex].isOpened = true;
          notifyListeners();
        }

        return {
          "success": true,
          "message": "Request marked as opened successfully"
        };
      } else {
        return {
          "success": false,
          "message": "Failed to mark as opened (status ${response.statusCode})"
        };
      }
    } on io.SocketException {
      return {
        "success": false,
        "message": "No internet connection. Please check your network."
      };
    } catch (error, stackTrace) {
      debugPrint('markOpened error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return {"success": false, "message": "An error occurred: $error"};
    }
  }
}
