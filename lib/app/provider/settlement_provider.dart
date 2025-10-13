import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/response/settlement_model.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

class SettlementProvider with ChangeNotifier {
  List<SettlementRecord> _records = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SettlementRecord> get records => _records;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchSettlementRecords() async {
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final String apiUrl = ApiConstant.getSettlementsByUserId(user!.id);
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);

    try {
      //final response = await http.get(url);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final parsed = SettlementResponse.fromJson(decoded);
        _records = parsed.data;
      } else {
        _errorMessage = 'Failed to load data (${response.statusCode})';
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}
