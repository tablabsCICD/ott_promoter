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
      addUser: json["addUser"] == true,
      manageUser: json["manageUser"] == true,
      addPromoter: json["addPromoter"] == true,
      managePromoter: json["managePromoter"] == true,
      approvePromoter: json["approvePromoter"] == true,
      manageMediaHouse: json["manageMediaHouse"] == true,
      manageContent: json["manageContent"] == true,
      manageTrasaction: json["manageTrasaction"] == true,
      manageHelpDesk: json["manageHelpDesk"] == true,
      helpDesk: json["helpDesk"] == true,
    );
  }
}
