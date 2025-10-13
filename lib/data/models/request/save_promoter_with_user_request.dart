class SavePromoterWithUserRequest {
  String? access;
  String? addressProof;
  String? area;
  String? bankAccountNumber;
  String? bankIfscNumber;
  String? bankProof;
  String? city;
  String? country;
  String? createdDate;
  String? district;
  String? dob;
  String? emailId;
  int? id;
  String? identityProof;
  String? level;
  String? mobileNumber;
  String? pincode;
  int? promoterId;
  String? promoterName;
  String? refferedBy;
  String? role;
  String? state;
  String? taluka;

  SavePromoterWithUserRequest({
    this.access,
    this.addressProof,
    this.area,
    this.bankAccountNumber,
    this.bankIfscNumber,
    this.bankProof,
    this.city,
    this.country,
    this.createdDate,
    this.district,
    this.dob,
    this.emailId,
    this.id,
    this.identityProof,
    this.level,
    this.mobileNumber,
    this.pincode,
    this.promoterId,
    this.promoterName,
    this.refferedBy,
    this.role,
    this.state,
    this.taluka,
  });

  factory SavePromoterWithUserRequest.fromJson(Map<String, dynamic> json) =>
      SavePromoterWithUserRequest(
        access: json["access"],
        addressProof: json["addressProof"],
        area: json["area"],
        bankAccountNumber: json["bankAccountNumber"],
        bankIfscNumber: json["bankIFSCNumber"],
        bankProof: json["bankProof"],
        city: json["city"],
        country: json["country"],
        createdDate: json["createdDate"],
        district: json["district"],
        dob: json["dob"],
        emailId: json["emailId"],
        id: json["id"],
        identityProof: json["identityProof"],
        level: json["level"],
        mobileNumber: json["mobileNumber"],
        pincode: json["pincode"],
        promoterId: json["promoterId"],
        promoterName: json["promoterName"],
        refferedBy: json["refferedBy"],
        role: json["role"],
        state: json["state"],
        taluka: json["taluka"],
      );

  Map<String, dynamic> toJson() => {
        "access": access,
        "addressProof": addressProof,
        "area": area,
        "bankAccountNumber": bankAccountNumber,
        "bankIFSCNumber": bankIfscNumber,
        "bankProof": bankProof,
        "city": city,
        "country": country,
        "createdDate": createdDate,
        "district": district,
        "dob": dob,
        "emailId": emailId,
        "id": id,
        "identityProof": identityProof,
        "level": level,
        "mobileNumber": mobileNumber,
        "pincode": pincode,
        "promoterId": promoterId,
        "promoterName": promoterName,
        "refferedBy": refferedBy,
        "role": role,
        "state": state,
        "taluka": taluka,
      };
}
