import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/entity/movie_model.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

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

  List<MovieModel> _userPurchasedContent = [];
  List<MovieModel> get contentPurchased => _userPurchasedContent;

  // Clear previous user's purchased content
  void clearContentPurchased() {
    _userPurchasedContent = [];
    notifyListeners();
  }

  // Fetch content purchased by a specific user
  Future<void> getContentPurchasedByUserId(int id) async {
    final String apiUrl = ApiConstant.getContentPurchasedByUserId(id);
    final ApiHelper apiHelper = ApiHelper();
    try {
      final response = await apiHelper.getApi(apiUrl);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        //log('userContent==== ${json.encode(jsonData['data']['userContent'])}');

        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> contentList =
              jsonData['data']['userContent'] ?? [];

          _userPurchasedContent =
              contentList.map((item) => MovieModel.fromJson(item)).toList();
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
}
