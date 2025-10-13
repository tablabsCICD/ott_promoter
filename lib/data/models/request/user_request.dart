class UserRequest {
  //bool? active;
  bool? admin;
  String? age;
  String? area;
  String? city;
  String? country;
  String? deviceId;
  String? deviceName;
  String? deviceToken;
  String? district;
  String? dob;
  String? emailId;
  String? firstName;
  String? gender;
  int? id; // <-- added
  String? joinDate;
  List<String>? languages; // <-- added
  String? lastName;
  int? locationId;
  String? mobileNumber;
  String? officeBuilding;
  String? osName;
  String? password;
  String? pincode;
  String? profilePhoto;
  String? refferedBy;
  //List<String>? role;
  String? state;
  String? taluka;
  bool? verified;

  UserRequest({
    //this.active,
    this.admin,
    this.age,
    this.area,
    this.city,
    this.country,
    this.deviceId,
    this.deviceName,
    this.deviceToken,
    this.district,
    this.dob,
    this.emailId,
    this.firstName,
    this.gender,
    this.id, // <-- added
    this.joinDate,
    this.languages, // <-- added
    this.lastName,
    this.locationId,
    this.mobileNumber,
    this.officeBuilding,
    this.osName,
    this.password,
    this.pincode,
    this.profilePhoto,
    this.refferedBy,
    //this.role,
    this.state,
    this.taluka,
    this.verified,
  });

  UserRequest.fromJson(Map<String, dynamic> json) {
    //active = json['active'];
    admin = json['admin'];
    age = json['age'];
    area = json['area'];
    city = json['city'];
    country = json['country'];
    deviceId = json['deviceId'];
    deviceName = json['deviceName'];
    deviceToken = json['deviceToken'];
    district = json['district'];
    dob = json['dob'];
    emailId = json['emailId'];
    firstName = json['firstName'];
    gender = json['gender'];
    id = json['id']; // <-- added
    joinDate = json['joinDate'];
    languages = json['languages'] != null
        ? List<String>.from(json['languages'])
        : null; // <-- added
    lastName = json['lastName'];
    locationId = json['locationId'];
    mobileNumber = json['mobileNumber'];
    officeBuilding = json['officeBuilding'];
    osName = json['osName'];
    password = json['password'];
    pincode = json['pincode'];
    profilePhoto = json['profilePhoto'];
    refferedBy = json['refferedBy'];
    //role = json['role'] != null ? List<String>.from(json['role']) : null;
    state = json['state'];
    taluka = json['taluka'];
    verified = json['verified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    //data['active'] = active;
    data['admin'] = admin;
    data['age'] = age;
    data['area'] = area;
    data['city'] = city;
    data['country'] = country;
    data['deviceId'] = deviceId;
    data['deviceName'] = deviceName;
    data['deviceToken'] = deviceToken;
    data['district'] = district;
    data['dob'] = dob;
    data['emailId'] = emailId;
    data['firstName'] = firstName;
    data['gender'] = gender;
    data['id'] = id; // <-- added
    data['joinDate'] = joinDate;
    data['languages'] = languages; // <-- added
    data['lastName'] = lastName;
    data['locationId'] = locationId;
    data['mobileNumber'] = mobileNumber;
    data['officeBuilding'] = officeBuilding;
    data['osName'] = osName;
    data['password'] = password;
    data['pincode'] = pincode;
    data['profilePhoto'] = profilePhoto;
    data['refferedBy'] = refferedBy;
    // data['role'] = role;
    data['state'] = state;
    data['taluka'] = taluka;
    data['verified'] = verified;
    return data;
  }
}
