class LatestAccessControlResponse {
  final String? message;
  final LatestAccessControlData? data;
  final int? statusCode;
  final dynamic total;
  final bool? success;

  LatestAccessControlResponse({
    this.message,
    this.data,
    this.statusCode,
    this.total,
    this.success,
  });

  factory LatestAccessControlResponse.fromJson(Map<String, dynamic> json) {
    return LatestAccessControlResponse(
      message: json["message"],
      data: json["data"] == null
          ? null
          : LatestAccessControlData.fromJson(json["data"]),
      statusCode: json["statusCode"],
      total: json["total"],
      success: json["success"],
    );
  }
}

class LatestAccessControlData {
  final AccessControl? accessControl;

  LatestAccessControlData({this.accessControl});

  factory LatestAccessControlData.fromJson(Map<String, dynamic> json) {
    return LatestAccessControlData(
      accessControl: json["accessControl"] == null
          ? null
          : AccessControl.fromJson(json["accessControl"]),
    );
  }
}

class AccessControl {
  final int? id;
  final String? promoterLevel;
  final bool addUser;
  final bool manageUser;
  final bool addPromoter;
  final bool managePromoter;
  final bool approvePromoter;
  final bool manageMediaHouse;
  final bool manageContent;
  final bool manageTrasaction;
  final bool manageHelpDesk;
  final bool helpDesk;

  const AccessControl({
    this.id,
    this.promoterLevel,
    this.addUser = false,
    this.manageUser = false,
    this.addPromoter = false,
    this.managePromoter = false,
    this.approvePromoter = false,
    this.manageMediaHouse = false,
    this.manageContent = false,
    this.manageTrasaction = false,
    this.manageHelpDesk = false,
    this.helpDesk = false,
  });

  factory AccessControl.fromJson(Map<String, dynamic> json) {
    return AccessControl(
      id: json["id"],
      promoterLevel: json["promoterLevel"],
      addUser: _readBool(json["addUser"]),
      manageUser: _readBool(json["manageUser"]),
      addPromoter: _readBool(json["addPromoter"]),
      managePromoter: _readBool(json["managePromoter"]),
      approvePromoter: _readBool(json["approvePromoter"]),
      manageMediaHouse: _readBool(json["manageMediaHouse"]),
      manageContent: _readBool(json["manageContent"]),
      manageTrasaction: _readBool(json["manageTrasaction"]),
      manageHelpDesk: _readBool(json["manageHelpDesk"]),
      helpDesk: _readBool(json["helpDesk"]),
    );
  }

  static bool _readBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == "true" || normalized == "1";
    }
    return false;
  }
}
