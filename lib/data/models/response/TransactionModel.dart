import 'package:promoter_ott/data/models/entity/movie_model.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

class TransactionModel {
  final int id;
  final double price;
  final String status;
  final String refferedBy;
  final int dateFrom;
  final int dateTo;
  final MovieModel movie;
  final User user;

  TransactionModel({
    required this.id,
    required this.price,
    required this.status,
    required this.refferedBy,
    required this.dateFrom,
    required this.dateTo,
    required this.movie,
    required this.user,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      price: (json['price'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      refferedBy: json['refferedBy'] ?? '',
      dateFrom: json['dateFrom'],
      dateTo: json['dateTo'],
      movie: MovieModel.fromJson(json['movie']),
      user: User.fromJson(json['user']),
    );
  }
}
