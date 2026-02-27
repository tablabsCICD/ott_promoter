import 'package:promoter_ott/data/models/entity/promoter.dart';

class AddPromoterResponse {
  String? message;
  Data? data;
  int? statusCode;
  bool? success;

  AddPromoterResponse({this.message, this.data, this.statusCode, this.success});

  AddPromoterResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    statusCode = json['statusCode'];
    success = json['success'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['statusCode'] = statusCode;
    data['success'] = success;
    return data;
  }
}

class Data {
  PromoterObject? promoterObject;

  Data({this.promoterObject});

  Data.fromJson(Map<String, dynamic> json) {
    final promoterJson =
        json['Promoters'] ?? json['Promoter'] ?? json['promoter'];
    promoterObject =
        promoterJson != null ? PromoterObject.fromJson(promoterJson) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (promoterObject != null) {
      data['Promoters'] = promoterObject!.toJson();
    }
    return data;
  }
}
