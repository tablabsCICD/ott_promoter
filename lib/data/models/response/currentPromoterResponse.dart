import 'dart:convert';

import 'package:promoter_ott/data/models/entity/promoter.dart';

PromoterResponse promoterResponseFromJson(String str) =>
    PromoterResponse.fromJson(json.decode(str));

String promoterResponseToJson(PromoterResponse data) =>
    json.encode(data.toJson());

class PromoterResponse {
  String? message;
  Data? data;
  int? statusCode;
  bool? success;

  PromoterResponse({
    this.message,
    this.data,
    this.statusCode,
    this.success,
  });

  factory PromoterResponse.fromJson(Map<String, dynamic> json) =>
      PromoterResponse(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        statusCode: json["statusCode"],
        success: json["success"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
        "statusCode": statusCode,
        "success": success,
      };
}

class Data {
  PromoterObject? cast;

  Data({
    this.cast,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        cast:
            json["cast"] == null ? null : PromoterObject.fromJson(json["cast"]),
      );

  Map<String, dynamic> toJson() => {
        "cast": cast?.toJson(),
      };
}
