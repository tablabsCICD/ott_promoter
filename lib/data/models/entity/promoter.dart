import 'package:promoter_ott/data/models/entity/location.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

class PromoterObject {
  int? id;
  String? promoterName;
  String? level;
  Location? location;
  User? userId;
  String? role;
  String? status;
  String? access;
  DateTime? createdDate;
  dynamic promoterId;
  bool? active;

  PromoterObject({
    this.id,
    this.promoterName,
    this.level,
    this.location,
    this.userId,
    this.role,
    this.status,
    this.access,
    this.createdDate,
    this.promoterId,
    this.active,
  });

  factory PromoterObject.fromJson(Map<String, dynamic> json) => PromoterObject(
        id: json["id"],
        promoterName: json["promoterName"],
        level: json["level"],
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        userId: json["userId"] == null ? null : User.fromJson(json["userId"]),
        role: json["role"],
        status: json["status"],
        access: json["access"],
        createdDate: json["createdDate"] == null
            ? null
            : DateTime.parse(json["createdDate"]),
        promoterId: json["promoterId"],
        active: json["active"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "promoterName": promoterName,
        "level": level,
        "location": location?.toJson(),
        "userId": userId?.toJson(),
        "role": role,
        "status": status,
        "access": access,
        "createdDate":
            "${createdDate!.year.toString().padLeft(4, '0')}-${createdDate!.month.toString().padLeft(2, '0')}-${createdDate!.day.toString().padLeft(2, '0')}",
        "promoterId": promoterId,
        "active": active,
      };
}
