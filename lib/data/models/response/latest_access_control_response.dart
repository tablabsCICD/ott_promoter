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
    final dataJson = _readMap(json["data"]) ??
        _readMap(json["accessControl"]) ??
        _readMap(json["AccessControl"]) ??
        _readMap(json["access_control"]) ??
        _readMap(json["accesscontrol"]) ??
        json;

    return LatestAccessControlResponse(
      message: json["message"],
      data: LatestAccessControlData.fromJson(dataJson),
      statusCode: json["statusCode"],
      total: json["total"],
      success: json["success"],
    );
  }

  static Map<String, dynamic>? _readMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List && value.isNotEmpty) return _readMap(value.first);
    return null;
  }
}

class LatestAccessControlData {
  final AccessControl? accessControl;

  LatestAccessControlData({this.accessControl});

  factory LatestAccessControlData.fromJson(Map<String, dynamic> json) {
    final accessControlJson = _readMap(json["accessControl"]) ??
        _readMap(json["AccessControl"]) ??
        _readMap(json["access_control"]) ??
        _readMap(json["accesscontrol"]) ??
        json;

    return LatestAccessControlData(
      accessControl: AccessControl.fromJson(accessControlJson),
    );
  }

  static Map<String, dynamic>? _readMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List && value.isNotEmpty) return _readMap(value.first);
    return null;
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
      addUser: _readAnyBool(json, ["addUser", "addUsers", "add_user"]),
      manageUser:
          _readAnyBool(json, ["manageUser", "manageUsers", "manage_user"]),
      addPromoter: _readAnyBool(
        json,
        ["addPromoter", "addPromoters", "add_promoter", "add_promoters"],
      ),
      managePromoter: _readAnyBool(
        json,
        [
          "managePromoter",
          "managePromoters",
          "manage_promoter",
          "manage_promoters",
        ],
      ),
      approvePromoter: _readAnyBool(
        json,
        [
          "approvePromoter",
          "approvePromoters",
          "approve_promoter",
          "approve_promoters",
        ],
      ),
      manageMediaHouse: _readAnyBool(
        json,
        ["manageMediaHouse", "manageMediaHouses", "manage_media_house"],
      ),
      manageContent: _readAnyBool(
        json,
        ["manageContent", "manageContents", "manage_content"],
      ),
      manageTrasaction: _readAnyBool(
        json,
        ["manageTrasaction", "manageTransaction", "manage_transaction"],
      ),
      manageHelpDesk:
          _readAnyBool(json, ["manageHelpDesk", "manage_help_desk"]),
      helpDesk: _readAnyBool(json, ["helpDesk", "help_desk"]),
    );
  }

  static bool _readAnyBool(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json.containsKey(key)) {
        return _readBool(json[key]);
      }
    }
    return false;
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
