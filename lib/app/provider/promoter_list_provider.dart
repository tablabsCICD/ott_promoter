import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';

class PromoterListProvider with ChangeNotifier {
  List<PromoterObject> _promoters = [];
  bool _isLoading = false;
  String? _error;

  List<PromoterObject> get promoters => _promoters;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchPromoters(
    int promoterId,
    String? search,
    String? level,
  ) async {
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
      final String apiUrl =
          ApiConstant.getPromoterListByPromoterId(promoterId, search, level);
      final ApiHelper apiHelper = ApiHelper();
      final response = await apiHelper.getApi(apiUrl);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> dataList = jsonData['data']['data'] ?? [];
          _promoters = dataList.map((e) => PromoterObject.fromJson(e)).toList();
        } else {
          _error = "No data found.";
        }
      } else {
        _error =
            "Failed to fetch promoters (Status code: ${response.statusCode})";
      }
    } catch (e) {
      _error = "Something went wrong: $e";
    }

    _isLoading = false;
    notifyListeners();
  }
}
