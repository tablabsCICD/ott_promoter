import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/data/models/response/dashboardResponse.dart';
import 'package:promoter_ott/data/models/response/promoter_dashboard_overview.dart';

class CountDashboardProvider extends ChangeNotifier {
  PromoterDashboardOverview _overview = const PromoterDashboardOverview.zero();
  PromoterDashboardOverview get overview => _overview;
  bool _isOverviewLoading = false;
  bool get isOverviewLoading => _isOverviewLoading;
  String? _overviewError;
  String? get overviewError => _overviewError;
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
    // Future.microtask(() => getDashboardData());
  }

  // Fetch Dashboard Data
  /* Future<void> getDashboardData(
      {LocationFilterProvider? locationFilterProvider}) async {
    try {
      // Load filters from provider
      if (locationFilterProvider != null) {
        await locationFilterProvider.loadFilters();
      }

      // TEMPORARY: Use promoter 8 summary counts until the dashboard overview
      // API is ready. Restore dashboardCountLocationFilter when requested.
      const String apiUrl =
          '${ApiConstant.baseUrl}api/promotersLineChartsLocation/AllCount'
          '?promoterId=8&nation=null&state=null&district=null&taluka=null';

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
              case "Total Incentive":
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
 */
  Future<void> getPromoterDashboardOverview() async {
    final preferences = LocalSharePreferences.localSharePreferences;
    final promoter = await preferences.getPromoter();
    final user = await preferences.getUser();
    if (promoter?.id == null || user?.id == null) {
      _overviewError = 'Promoter account information is unavailable.';
      notifyListeners();
      return;
    }

    _isOverviewLoading = true;
    _overviewError = null;
    notifyListeners();
    try {
      final response = await ApiHelper().getApi(
        ApiConstant.promoterDashboardOverview(
          userId: user!.id!,
          promoterId: promoter!.id!,
        ),
      );
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! Map) {
        throw const FormatException('Invalid dashboard overview response');
      }
      if (decoded['success'] == false) {
        throw const FormatException('Dashboard overview request failed');
      }
      _overview = PromoterDashboardOverview.fromJson(
        Map<String, dynamic>.from(decoded['data'] as Map),
      );
    } catch (_) {
      _overview = const PromoterDashboardOverview.zero();
      _overviewError = 'Unable to load dashboard overview.';
    } finally {
      _isOverviewLoading = false;
      notifyListeners();
    }
  }
}
