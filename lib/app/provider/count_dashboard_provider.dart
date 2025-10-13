import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/response/dashboardResponse.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CountDashboardProvider extends ChangeNotifier {
  List<DashboardData> _dashboardDataList = [];
  List<DashboardData> get dashboardDataList => _dashboardDataList;

  num _totalUser = 0;
  num get totalUser => _totalUser;

  num _totalIncentive = 0;
  num get totalIncentive => _totalIncentive;

  num _totalStatePromoter = 0;
  num get totalStatePromoter => _totalStatePromoter;

  num _totalDistrictPromoter = 0;
  num get totalDistrictPromoter => _totalDistrictPromoter;

  num _totalTalukaPromoter = 0;
  num get totalTalukaPromoter => _totalTalukaPromoter;

  // Initialize provider separately after creation
  void initialize(BuildContext context) {
    //log('Initializing CountDashboardProvider...');
    Future.microtask(() => getDashboardData());
  }

  // Fetch Dashboard Data
  Future<void> getDashboardData(
      {LocationFilterProvider? locationFilterProvider}) async {
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();

    try {
      // Load filters from provider
      if (locationFilterProvider != null) {
        await locationFilterProvider.loadFilters();
      }

      final String? savedCountry = locationFilterProvider?.country;
      final String? savedState = locationFilterProvider?.state;
      final String? savedDistrict = locationFilterProvider?.district;
      final String? savedTaluka = locationFilterProvider?.taluka;

      final String apiUrl = ApiConstant.dashboardCountLocationFilter(
          promoter!.id, savedCountry, savedState, savedDistrict, savedTaluka);

      //log(apiUrl);

      final ApiHelper apiHelper = ApiHelper();
      final response = await apiHelper.getApi(apiUrl);
      //log(response.body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);
        final DashbordResponse dashboardResponse =
            DashbordResponse.fromJson(responseBody);

        if (dashboardResponse.success! && dashboardResponse.data != null) {
          _dashboardDataList = dashboardResponse.data!;
          _totalUser = _totalIncentive = _totalStatePromoter =
              _totalDistrictPromoter = _totalTalukaPromoter = 0;

          for (var element in _dashboardDataList) {
            switch (element.label) {
              case "Total Users":
                _totalUser = element.value ?? 0;
                break;
              case "Total User Incentive":
                _totalIncentive = element.value ?? 0;
                break;

              case "State level promoter count":
                _totalStatePromoter = element.value ?? 0;
                break;
              case "District level promoter count":
                _totalDistrictPromoter = element.value ?? 0;
                break;
              case "Taluka level promoter count":
                _totalTalukaPromoter = element.value ?? 0;
                break;
            }
          }

          notifyListeners();
        }
      }
    } catch (error) {
      //log("Error fetching dashboard data: $error");
    }
  }
}
