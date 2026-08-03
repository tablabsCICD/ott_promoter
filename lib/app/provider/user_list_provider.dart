import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/data/models/response/user_content_response.dart';

class UserListProvider with ChangeNotifier {
  List<User> _users = [];
  bool _isLoading = false;
  String? _error;

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get promoterId from SharedPreferences
      PromoterObject? promoter =
          await LocalSharePreferences.localSharePreferences.getPromoter();

      if (promoter == null || promoter.id == null) {
        _error = "Promoter info not available.";
        _isLoading = false;
        notifyListeners();
        return;
      }

      final String apiUrl = ApiConstant.getUserListByPromoterId(promoter.id!);
      final ApiHelper apiHelper = ApiHelper();
      final response = await apiHelper.getApi(apiUrl);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> dataList = jsonData['data']['data'] ?? [];
          _users = dataList.map((e) => User.fromJson(e)).toList();
        } else {
          _error = "No data found.";
        }
      } else {
        _error = "Failed to fetch users (Status code: ${response.statusCode})";
      }
    } catch (e) {
      _error = "Something went wrong: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  List<UserContentItem> _userPurchasedContent = [];
  List<UserContentItem> _userGiftedContent = [];
  List<UserContentItem> get contentPurchased => _userPurchasedContent;
  List<UserContentItem> get giftedContent => _userGiftedContent;

  // Clear previous user's purchased content
  void clearContentPurchased() {
    _userPurchasedContent = [];
    _userGiftedContent = [];
    notifyListeners();
  }

  // Fetch content purchased by a specific user
  Future<void> getContentPurchasedByUserId(
    int id, {
    String? filter,
    String? contentTab,
  }) async {
    final String apiUrl = ApiConstant.getContentPurchasedByUserId(
      id,
      filter: filter,
      contentTab: contentTab,
    );
    final ApiHelper apiHelper = ApiHelper();
    try {
      final response = await apiHelper.getApi(apiUrl);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        //log('userContent==== ${json.encode(jsonData['data']['userContent'])}');

        if (jsonData['success'] == true && jsonData['data'] != null) {
          _userPurchasedContent = _parseUserContent(
            jsonData['data'],
            expectedSource: 'Purchased',
          );
          _userGiftedContent = _parseUserContent(
            jsonData['data'],
            expectedSource: 'Gifted',
          );
        } else {
          _error = "No content found.";
        }
      } else {
        _error =
            "Failed to fetch content (Status code: ${response.statusCode})";
      }
    } catch (e) {
      _error = "Something went wrong: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  List<UserContentItem> _parseUserContent(
    dynamic data, {
    required String expectedSource,
  }) {
    final items = <UserContentItem>[];

    void collect(dynamic value, String keyHint) {
      if (value is Map<String, dynamic>) {
        value.forEach((key, child) => collect(child, key));
        return;
      }

      if (value is! List) return;

      final key = keyHint.toLowerCase();
      final fallbackType = _contentTypeFromKey(key);
      for (final item in value) {
        if (item is Map<String, dynamic>) {
          final source = key.contains('gift') || item['isGifted'] == true
              ? 'Gifted'
              : 'Purchased';
          if (source != expectedSource) continue;

          final isGiftedPurchase = item['isGifted'] == true;
          if (key == 'usercontent' &&
              ((expectedSource == 'Gifted') != isGiftedPurchase)) {
            continue;
          }

          items.add(
            UserContentItem.fromJson(
              item,
              source: source,
              fallbackType: fallbackType,
            ),
          );
        }
      }
    }

    collect(data, '');
    return _dedupeContent(items);
  }

  String _contentTypeFromKey(String key) {
    if (key.contains('series')) return 'Series';
    if (key.contains('short')) return 'Short';
    if (key.contains('music')) return 'Music';
    if (key.contains('movie')) return 'Movie';
    return 'Content';
  }

  List<UserContentItem> _dedupeContent(List<UserContentItem> items) {
    final seen = <String>{};
    return items.where((item) {
      final key = '${item.source}-${item.type}-${item.id}-${item.title}-${item.date}';
      return seen.add(key);
    }).toList();
  }
}
