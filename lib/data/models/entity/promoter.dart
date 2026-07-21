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
  String? bankProof;
  String? identityProof;
  String? addressProof;
  String? profilePhoto;
  String? blankCheck;
  String? bankName;
  String? bankHolderName;
  String? bankAccountNumber;
  String? bankIFSCNumber;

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
    this.bankProof,
    this.identityProof,
    this.addressProof,
    this.profilePhoto,
    this.blankCheck,
    this.bankName,
    this.bankHolderName,
    this.bankAccountNumber,
    this.bankIFSCNumber,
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
        bankProof: json["bankProof"],
        identityProof: json["identityProof"],
        addressProof: json["addressProof"],
        profilePhoto: json["profilePhoto"],
        blankCheck: json["blankCheck"],
        bankName: json["bankName"],
        bankHolderName: json["bankHolderName"],
        bankAccountNumber: json["bankAccountNumber"],
        bankIFSCNumber: json["bankIFSCNumber"],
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
        "bankProof": bankProof,
        "identityProof": identityProof,
        "addressProof": addressProof,
        "profilePhoto": profilePhoto,
        "blankCheck": blankCheck,
        "bankName": bankName,
        "bankHolderName": bankHolderName,
        "bankAccountNumber": bankAccountNumber,
        "bankIFSCNumber": bankIFSCNumber,
      };
}
