import 'package:promoter_ott/data/models/entity/movie_model.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

class TransactionModel {
  int? id;
  int? contentPercentage;
  int? dateFrom;
  int? dateTo;
  String? refferedBy;
  int? price;
  bool? isGifted;
  int? userIdGiftFrom;
  int? userIdGiftTo;
  MovieModel? movie;
  User? user;
  String? status;
  bool? active;

  TransactionModel({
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

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      contentPercentage: json['contentPercentage'],
      dateFrom: json['dateFrom'],
      dateTo: json['dateTo'],
      refferedBy: json['refferedBy'],
      price: json['price'],
      isGifted: json['isGifted'],
      userIdGiftFrom: json['userIdGiftFrom'],
      userIdGiftTo: json['userIdGiftTo'],
      movie: json['movie'] != null ? MovieModel.fromJson(json['movie']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      status: json['status'],
      active: json['active'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'contentPercentage': contentPercentage,
        'dateFrom': dateFrom,
        'dateTo': dateTo,
        'refferedBy': refferedBy,
        'price': price,
        'isGifted': isGifted,
        'userIdGiftFrom': userIdGiftFrom,
        'userIdGiftTo': userIdGiftTo,
        'movie': movie?.toJson(),
        'user': user?.toJson(),
        'status': status,
        'active': active,
      };
}
