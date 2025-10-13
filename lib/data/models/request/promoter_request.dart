class PromoterRequest {
  String? message;
  Data? data;
  int? statusCode;
  bool? success;

  PromoterRequest({
    this.message,
    this.data,
    this.statusCode,
    this.success,
  });

  factory PromoterRequest.fromJson(Map<String, dynamic> json) =>
      PromoterRequest(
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
  Cast? cast;

  Data({
    this.cast,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        cast: json["cast"] == null ? null : Cast.fromJson(json["cast"]),
      );

  Map<String, dynamic> toJson() => {
        "cast": cast?.toJson(),
      };
}

class Cast {
  int? id;
  String? promoterName;
  String? level;
  Location? location;
  UserId? userId;
  String? role;
  String? status;
  String? access;
  String? createdDate;
  dynamic promoterId;
  bool? active;

  Cast({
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

  factory Cast.fromJson(Map<String, dynamic> json) => Cast(
        id: json["id"],
        promoterName: json["promoterName"],
        level: json["level"],
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        userId: json["userId"] == null ? null : UserId.fromJson(json["userId"]),
        role: json["role"],
        status: json["status"],
        access: json["access"],
        createdDate: json["createdDate"],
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
        "createdDate": createdDate,
        "promoterId": promoterId,
        "active": active,
      };
}

class Location {
  int? id;
  String? country;
  String? state;
  String? district;
  String? taluka;
  String? city;
  String? area;
  String? pincode;
  String? officeBuilding;

  Location({
    this.id,
    this.country,
    this.state,
    this.district,
    this.taluka,
    this.city,
    this.area,
    this.pincode,
    this.officeBuilding,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        id: json["id"],
        country: json["country"],
        state: json["state"],
        district: json["district"],
        taluka: json["taluka"],
        city: json["city"],
        area: json["area"],
        pincode: json["pincode"],
        officeBuilding: json["officeBuilding"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "country": country,
        "state": state,
        "district": district,
        "taluka": taluka,
        "city": city,
        "area": area,
        "pincode": pincode,
        "officeBuilding": officeBuilding,
      };
}

class UserId {
  int? id;
  String? firstName;
  String? lastName;
  String? mobileNumber;
  String? emailId;
  String? profilePhoto;
  String? password;
  dynamic otp;
  String? deviceId;
  dynamic deviceToken;
  String? deviceName;
  String? osName;
  String? registrationDate;
  String? age;
  String? dob;
  String? joinDate;
  String? gender;
  Location? location;
  String? refferCode;
  String? refferedBy;
  List<String>? role;
  bool? active;
  bool? admin;
  bool? verified;

  UserId({
    this.id,
    this.firstName,
    this.lastName,
    this.mobileNumber,
    this.emailId,
    this.profilePhoto,
    this.password,
    this.otp,
    this.deviceId,
    this.deviceToken,
    this.deviceName,
    this.osName,
    this.registrationDate,
    this.age,
    this.dob,
    this.joinDate,
    this.gender,
    this.location,
    this.refferCode,
    this.refferedBy,
    this.role,
    this.active,
    this.admin,
    this.verified,
  });

  factory UserId.fromJson(Map<String, dynamic> json) => UserId(
        id: json["id"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        mobileNumber: json["mobileNumber"],
        emailId: json["emailId"],
        profilePhoto: json["profilePhoto"],
        password: json["password"],
        otp: json["otp"],
        deviceId: json["deviceId"],
        deviceToken: json["deviceToken"],
        deviceName: json["deviceName"],
        osName: json["osName"],
        registrationDate: json["registrationDate"],
        age: json["age"],
        dob: json["dob"],
        joinDate: json["joinDate"],
        gender: json["gender"],
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        refferCode: json["refferCode"],
        refferedBy: json["refferedBy"],
        role: json["role"] == null
            ? []
            : List<String>.from(json["role"]!.map((x) => x)),
        active: json["active"],
        admin: json["admin"],
        verified: json["verified"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "firstName": firstName,
        "lastName": lastName,
        "mobileNumber": mobileNumber,
        "emailId": emailId,
        "profilePhoto": profilePhoto,
        "password": password,
        "otp": otp,
        "deviceId": deviceId,
        "deviceToken": deviceToken,
        "deviceName": deviceName,
        "osName": osName,
        "registrationDate": registrationDate,
        "age": age,
        "dob": dob,
        "joinDate": joinDate,
        "gender": gender,
        "location": location?.toJson(),
        "refferCode": refferCode,
        "refferedBy": refferedBy,
        "role": role == null ? [] : List<dynamic>.from(role!.map((x) => x)),
        "active": active,
        "admin": admin,
        "verified": verified,
      };
}
