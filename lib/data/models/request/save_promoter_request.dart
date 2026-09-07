class SavePromoterRequest {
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
  int? id;
  String? identityProof;
  String? level;
  String? password;
  String? pincode;
  int? promoterId;
  String? promoterName;
  String? role;
  String? state;
  String? taluka;
  int? userId;

  SavePromoterRequest({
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
    this.id,
    this.identityProof,
    this.level,
    this.password,
    this.pincode,
    this.promoterId,
    this.promoterName,
    this.role,
    this.state,
    this.taluka,
    this.userId,
  });

  factory SavePromoterRequest.fromJson(Map<String, dynamic> json) =>
      SavePromoterRequest(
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
        id: json["id"],
        identityProof: json["identityProof"],
        level: json["level"],
        password: json["password"],
        pincode: json["pincode"],
        promoterId: json["promoterId"],
        promoterName: json["promoterName"],
        role: json["role"],
        state: json["state"],
        taluka: json["taluka"],
        userId: json["userId"],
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
        "id": id,
        "identityProof": identityProof,
        "level": level,
        "password": password,
        "pincode": pincode,
        "promoterId": promoterId,
        "promoterName": promoterName,
        "role": role,
        "state": state,
        "taluka": taluka,
        "userId": userId,
      };
}
