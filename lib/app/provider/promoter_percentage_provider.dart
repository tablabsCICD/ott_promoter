import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/data/models/response/promoter_percentage_model.dart';

class PromoterPercentageProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  PromoterPercentage? _latest;
  List<PromoterPercentage> _history = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PromoterPercentage? get latest => _latest;
  List<PromoterPercentage> get history => _history;

  Future<void> fetchPercentages(String level) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiHelper().getApi(
        ApiConstant.activePromoterPercentageByLevel(level),
      );
      final decoded = json.decode(response.body);
      final body = decoded is Map<String, dynamic>
          ? decoded
          : Map<String, dynamic>.from(decoded as Map);

      if (response.statusCode != 200 || body['success'] == false) {
        _latest = null;
        _history = [];
        _errorMessage =
            (body['message'] ?? 'Unable to load promoter percentage')
                .toString();
        return;
      }

      final data = body['data'];
      if (data is! Map) {
        _latest = null;
        _history = [];
        _errorMessage = 'No percentage assigned for $level level yet.';
        return;
      }

      final percentage = PromoterPercentage.fromJson(
        Map<String, dynamic>.from(data),
      );
      _latest = percentage;
      _history = [percentage];
    } catch (error) {
      _latest = null;
      _history = [];
      _errorMessage = 'Unable to load promoter percentage: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
