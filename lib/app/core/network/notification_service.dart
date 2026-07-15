import 'dart:convert';

import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/data/models/response/user_push_notification.dart';

class NotificationService {
  final ApiHelper _apiHelper;

  NotificationService({ApiHelper? apiHelper})
      : _apiHelper = apiHelper ?? ApiHelper();

  Future<UserNotificationPageData> getUserPushNotifications({
    required int userId,
    int pageNo = 0,
    int pageSize = 20,
  }) async {
    if (userId <= 0 || pageNo < 0 || pageSize < 1) {
      throw const NotificationServiceException(
        'Invalid notification request.',
      );
    }

    final response = await _apiHelper.getApi(
      ApiConstant.getUserPushNotifications(
        userId: userId,
        pageNo: pageNo,
        pageSize: pageSize,
      ),
    );
    Map<String, dynamic>? body;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) body = Map<String, dynamic>.from(decoded);
    } catch (_) {}

    if (response.statusCode != 200 ||
        body?['success'] != true ||
        body?['data'] is! Map) {
      throw NotificationServiceException(
        body?['message']?.toString() ??
            'Unable to load notifications. Please try again.',
        statusCode: response.statusCode,
      );
    }

    return UserNotificationPageData.fromJson(
      Map<String, dynamic>.from(body!['data'] as Map),
    );
  }
}

class NotificationServiceException implements Exception {
  final String message;
  final int? statusCode;

  const NotificationServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
