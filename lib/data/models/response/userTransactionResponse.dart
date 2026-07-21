import 'package:promoter_ott/data/models/entity/movie_model.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

class UserTransactionResponse {
  String? message;
  List<UserTransactionData>? data;
  int? statusCode;
  bool? success;

  UserTransactionResponse({
    this.message,
    this.data,
    this.statusCode,
    this.success,
  });

  factory UserTransactionResponse.fromJson(Map<String, dynamic> json) =>
      UserTransactionResponse(
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<UserTransactionData>.from(
                json["data"]!.map((x) => UserTransactionData.fromJson(x))),
        statusCode: (json["statusCode"] as num?)?.toInt(),
        // The promoter/list endpoint currently omits `success` on a valid
        // response. A list-valued data field is therefore also a success.
        success: json["success"] as bool? ?? json["data"] is List,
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

class UserTransactionData {
  int? id;
  double? contentPercentage;
  int? dateFrom;
  int? dateTo;
  String? refferedBy;
  double? price;
  bool? isGifted;
  int? userIdGiftFrom;
  int? userIdGiftTo;
  MovieModel? movie;
  User? user;
  String? status;
  bool? active;

  UserTransactionData({
    this.id,
    this.contentPercentage,
    this.dateFrom,
    this.dateTo,
    this.refferedBy,
    this.price,
    this.isGifted,
    this.userIdGiftFrom,
    this.userIdGiftTo,
    this.movie,
    this.user,
    this.status,
    this.active,
  });

  factory UserTransactionData.fromJson(Map<String, dynamic> json) =>
      UserTransactionData(
        id: (json["id"] as num?)?.toInt(),
        contentPercentage: (json["contentPercentage"] as num?)?.toDouble(),
        dateFrom: (json["dateFrom"] as num?)?.toInt(),
        dateTo: (json["dateTo"] as num?)?.toInt(),
        refferedBy: json["refferedBy"],
        price: (json["price"] as num?)?.toDouble(),
        isGifted: json["isGifted"],
        userIdGiftFrom: (json["userIdGiftFrom"] as num?)?.toInt(),
        userIdGiftTo: (json["userIdGiftTo"] as num?)?.toInt(),
        movie:
            json["movie"] == null ? null : MovieModel.fromJson(json["movie"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        status: json["status"],
        active: json["active"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "contentPercentage": contentPercentage,
        "dateFrom": dateFrom,
        "dateTo": dateTo,
        "refferedBy": refferedBy,
        "price": price,
        "isGifted": isGifted,
        "userIdGiftFrom": userIdGiftFrom,
        "userIdGiftTo": userIdGiftTo,
        "movie": movie?.toJson(),
        "user": user?.toJson(),
        "status": status,
        "active": active,
      };
}
