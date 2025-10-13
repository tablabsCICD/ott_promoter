class DashbordResponse {
  String? message;
  List<DashboardData>? data;
  int? statusCode;
  bool? success;

  DashbordResponse({
    this.message,
    this.data,
    this.statusCode,
    this.success,
  });

  factory DashbordResponse.fromJson(Map<String, dynamic> json) =>
      DashbordResponse(
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<DashboardData>.from(
                json["data"]!.map((x) => DashboardData.fromJson(x))),
        statusCode: json["statusCode"],
        success: json["success"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "statusCode": statusCode,
        "success": success,
      };
}

class DashboardData {
  String? label;
  num? value;

  DashboardData({
    this.label,
    this.value,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        label: json["label"],
        value: json["value"],
      );

  Map<String, dynamic> toJson() => {
        "label": label,
        "value": value,
      };
}
