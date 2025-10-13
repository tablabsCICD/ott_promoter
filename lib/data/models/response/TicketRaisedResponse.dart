import 'package:promoter_ott/data/models/entity/user.dart';

class TicketRaised {
  int? tickedId;
  String? topic;
  String? mobileNumber;
  String? email;
  User? user;
  int? userId;
  int? date;
  String? feedback;
  String? image;
  dynamic description;
  bool? isResolved;

  TicketRaised({
    this.tickedId,
    this.topic,
    this.mobileNumber,
    this.email,
    this.user,
    this.userId,
    this.date,
    this.feedback,
    this.image,
    this.description,
    this.isResolved,
  });

  factory TicketRaised.fromJson(Map<String, dynamic> json) => TicketRaised(
        tickedId: json["tickedId"],
        topic: json["topic"],
        mobileNumber: json["mobileNumber"],
        email: json["email"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        userId: json["userId"],
        date: json["date"],
        feedback: json["feedback"],
        image: json["image"],
        description: json["description"],
        isResolved: json["isResolved"],
      );

  Map<String, dynamic> toJson() => {
        "tickedId": tickedId,
        "topic": topic,
        "mobileNumber": mobileNumber,
        "email": email,
        "user": user?.toJson(),
        "userId": userId,
        "date": date,
        "feedback": feedback,
        "image": image,
        "description": description,
        "isResolved": isResolved,
      };
}
