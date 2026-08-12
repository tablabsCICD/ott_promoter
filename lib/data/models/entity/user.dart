import 'location.dart';

class User {
  int? id;
  String? firstName;
  String? lastName;
  String? mobileNumber;
  String? emailId;
  String? profilePhoto;
  String? password;
  String? otp;
  String? deviceId;
  String? deviceToken;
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
  String? referralLink;
  List<dynamic>? role;
  bool? active;
  bool? admin;
  bool? verified;

  User(
      {this.id,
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
      this.referralLink,
      this.role,
      this.active,
      this.admin,
      this.verified});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['firstName'] ?? "";
    lastName = json['lastName'] ?? "";
    mobileNumber = json['mobileNumber'] ?? "";
    emailId = json['emailId'] ?? "";
    profilePhoto = json['profilePhoto'] ?? "";
    password = json['password'] ?? "";
    otp = json['otp'] ?? "";
    deviceId = json['deviceId'] ?? "";
    deviceToken = json['deviceToken'] ?? "";
    deviceName = json['deviceName'] ?? "";
    osName = json['osName'] ?? "";
    registrationDate = json['registrationDate'] ?? "";
    age = json['age'] ?? "";
    dob = json['dob'] ?? "";
    joinDate = json['joinDate'] ?? "";
    gender = json['gender'] ?? "";
    location =
        json['location'] != null ? Location.fromJson(json['location']) : null;
    refferCode = json['refferCode'] ?? json['referralCode'];
    refferedBy = json['refferedBy'] ?? json['referredBy'];
    referralLink = json['referralLink'] ?? json['refferLink'] ?? json['referralUrl'];
    role = json['role'];
    if (json['role'] != null) {
      role = <String>[];
      json['role'].forEach((v) {
        role!.add((v));
      });
    }
    active = json['active'] ?? true;
    admin = json['admin'] ?? false;
    verified = json['verified'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobileNumber'] = mobileNumber;
    data['emailId'] = emailId;
    data['profilePhoto'] = profilePhoto;
    data['password'] = password;
    data['otp'] = otp;
    data['deviceId'] = deviceId;
    data['deviceToken'] = deviceToken;
    data['deviceName'] = deviceName;
    data['osName'] = osName;
    data['registrationDate'] = registrationDate;
    data['age'] = age;
    data['dob'] = dob;
    data['joinDate'] = joinDate;
    data['gender'] = gender;
    if (location != null) {
      data['location'] = location!.toJson();
    }
    data['refferCode'] = refferCode;
    if (refferedBy != null) {
      data['refferedBy'] = refferedBy;
    }
    if (referralLink != null) {
      data['referralLink'] = referralLink;
    }
    if (role != null) {
      data['role'] = role!.map((v) => v).toList();
    }
    data['active'] = active;
    data['admin'] = admin;
    data['verified'] = verified;
    return data;
  }
}
