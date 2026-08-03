class PromoterVersionControlResponse {
  final int? id;
  final String? version;
  final bool isMandatory;

  const PromoterVersionControlResponse({
    this.id,
    this.version,
    this.isMandatory = false,
  });

  factory PromoterVersionControlResponse.fromJson(Map<String, dynamic> json) {
    final versionJson = _readMap(json["data"]) ??
        _readMap(json["versionControl"]) ??
        _readMap(json["version_control"]) ??
        json;

    return PromoterVersionControlResponse(
      id: _readInt(versionJson["id"]),
      version: versionJson["version"]?.toString(),
      isMandatory: _readMandatory(versionJson) || _readMandatory(json),
    );
  }

  static List<PromoterVersionControlResponse> listFromJson(
    Map<String, dynamic> json,
  ) {
    final listJson = _readList(json["data"]) ??
        _readList(json["content"]) ??
        _readList(json["items"]) ??
        _readList(json["versions"]) ??
        const [];

    return listJson
        .map(_readMap)
        .whereType<Map<String, dynamic>>()
        .map(PromoterVersionControlResponse.fromJson)
        .toList();
  }

  static Map<String, dynamic>? _readMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List && value.isNotEmpty) return _readMap(value.first);
    return null;
  }

  static List<dynamic>? _readList(dynamic value) {
    if (value is List) return value;
    if (value is Map) {
      return _readList(value["content"]) ??
          _readList(value["items"]) ??
          _readList(value["versions"]);
    }
    return null;
  }

  static int? _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool _readMandatory(Map<String, dynamic> json) {
    final value = json["isMandatory"] ??
        json["mandatory"] ??
        json["forceUpdate"] ??
        json["isForceUpdate"] ??
        json["force_update"] ??
        json["updateType"];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == "true" ||
          normalized == "1" ||
          normalized == "mandatory" ||
          normalized == "force" ||
          normalized == "forced";
    }
    return false;
  }
}
