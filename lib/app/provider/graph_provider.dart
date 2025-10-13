import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/location_filter_provider.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';

class GraphProvider with ChangeNotifier {
  // dashboard card - User Count
  static Future<List<Map<String, dynamic>>> getUserGraphDataWithLocation({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
    LocationFilterProvider? locationFilterProvider,
  }) async {
    if (locationFilterProvider != null) {
      await locationFilterProvider.loadFilters();
    }

    final String? savedCountry = locationFilterProvider?.country;
    final String? savedState = locationFilterProvider?.state;
    final String? savedDistrict = locationFilterProvider?.district;
    final String? savedTaluka = locationFilterProvider?.taluka;
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    final apiUrl = ApiConstant.usersOnboardedGraphWithLocationByPromoterId(
      promoter!.id,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
      savedCountry,
      savedState,
      savedDistrict,
      savedTaluka,
    );
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    // log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }
// dashboard card - Total  Incentive

  static Future<List<Map<String, dynamic>>> getTotalIncentiveGraphWithLocation({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
    LocationFilterProvider? locationFilterProvider,
  }) async {
    if (locationFilterProvider != null) {
      await locationFilterProvider.loadFilters();
    }

    final String? savedCountry = locationFilterProvider?.country;
    final String? savedState = locationFilterProvider?.state;
    final String? savedDistrict = locationFilterProvider?.district;
    final String? savedTaluka = locationFilterProvider?.taluka;
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    final apiUrl = ApiConstant.totalIncentiveGraphWithLocationByUserId(
      user!.id,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
      savedCountry,
      savedState,
      savedDistrict,
      savedTaluka,
    );
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    // log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }

  // // dashboard card - Movies Promoted Count

  // static Future<List<Map<String, dynamic>>> getTotalSalesGraphData({
  //   bool isWeek = false,
  //   bool isMonth = false,
  //   bool isYear = false,
  //   DateTime? startDate,
  //   DateTime? endDate,
  //   LocationFilterProvider? locationFilterProvider,
  // }) async {
  //   if (locationFilterProvider != null) {
  //     await locationFilterProvider.loadFilters();
  //   }

  //   final String? savedCountry = locationFilterProvider?.country;
  //   final String? savedState = locationFilterProvider?.state;
  //   final String? savedDistrict = locationFilterProvider?.district;
  //   final String? savedTaluka = locationFilterProvider?.taluka;
  //   PromoterObject? promoter =
  //       await LocalSharePreferences.localSharePreferences.getPromoter();
  //   final apiUrl = ApiConstant.totalSalesGraphWithLocationByPromoterId(
  //     promoter!.id,
  //     startDate,
  //     endDate,
  //     isYear,
  //     isMonth,
  //     isWeek,
  //     savedCountry,
  //     savedState,
  //     savedDistrict,
  //     savedTaluka,
  //   );
  //   final ApiHelper apiHelper = ApiHelper();
  //   final response = await apiHelper.getApi(apiUrl);
  //   // log(response.toString());
  //   if (response.statusCode == 200) {
  //     final json = jsonDecode(response.body);
  //     if (json['success'] == true && json['data'] != null) {
  //       return List<Map<String, dynamic>>.from(json['data']);
  //     }
  //   }
  //   return [];
  // }
  // // dashboard card - Total User Incentive

  // static Future<List<Map<String, dynamic>>>
  //     getTotalUserIncentiveGraphWithLocation({
  //   bool isWeek = false,
  //   bool isMonth = false,
  //   bool isYear = false,
  //   DateTime? startDate,
  //   DateTime? endDate,
  //   LocationFilterProvider? locationFilterProvider,
  // }) async {
  //   if (locationFilterProvider != null) {
  //     await locationFilterProvider.loadFilters();
  //   }

  //   final String? savedCountry = locationFilterProvider?.country;
  //   final String? savedState = locationFilterProvider?.state;
  //   final String? savedDistrict = locationFilterProvider?.district;
  //   final String? savedTaluka = locationFilterProvider?.taluka;
  //   User? user = await LocalSharePreferences.localSharePreferences.getUser();
  //   final apiUrl = ApiConstant.totalUserIncentiveGraphWithLocationByUserId(
  //     user!.id,
  //     startDate,
  //     endDate,
  //     isYear,
  //     isMonth,
  //     isWeek,
  //     savedCountry,
  //     savedState,
  //     savedDistrict,
  //     savedTaluka,
  //   );
  //   final ApiHelper apiHelper = ApiHelper();
  //   final response = await apiHelper.getApi(apiUrl);
  //   // log(response.toString());
  //   if (response.statusCode == 200) {
  //     final json = jsonDecode(response.body);
  //     if (json['success'] == true && json['data'] != null) {
  //       return List<Map<String, dynamic>>.from(json['data']);
  //     }
  //   }
  //   return [];
  // }

  // // dashboard card - Total Movies Incentive

  // static Future<List<Map<String, dynamic>>>
  //     getTotalMoviesIncentiveGraphWithLocation({
  //   bool isWeek = false,
  //   bool isMonth = false,
  //   bool isYear = false,
  //   DateTime? startDate,
  //   DateTime? endDate,
  //   LocationFilterProvider? locationFilterProvider,
  // }) async {
  //   if (locationFilterProvider != null) {
  //     await locationFilterProvider.loadFilters();
  //   }

  //   final String? savedCountry = locationFilterProvider?.country;
  //   final String? savedState = locationFilterProvider?.state;
  //   final String? savedDistrict = locationFilterProvider?.district;
  //   final String? savedTaluka = locationFilterProvider?.taluka;
  //   User? user = await LocalSharePreferences.localSharePreferences.getUser();
  //   final apiUrl = ApiConstant.totalMoviesIncentiveWithLocation(
  //     user!.id,
  //     startDate,
  //     endDate,
  //     isYear,
  //     isMonth,
  //     isWeek,
  //     savedCountry,
  //     savedState,
  //     savedDistrict,
  //     savedTaluka,
  //   );
  //   final ApiHelper apiHelper = ApiHelper();
  //   final response = await apiHelper.getApi(apiUrl);
  //   // log(response.toString());
  //   if (response.statusCode == 200) {
  //     final json = jsonDecode(response.body);
  //     if (json['success'] == true && json['data'] != null) {
  //       return List<Map<String, dynamic>>.from(json['data']);
  //     }
  //   }
  //   return [];
  // }

  // dashboard card - Total Taluka Promoters

  static Future<List<Map<String, dynamic>>> getTotalTalukaPromotersGraphData({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
    LocationFilterProvider? locationFilterProvider,
  }) async {
    if (locationFilterProvider != null) {
      await locationFilterProvider.loadFilters();
    }

    final String? savedCountry = locationFilterProvider?.country;
    final String? savedState = locationFilterProvider?.state;
    final String? savedDistrict = locationFilterProvider?.district;
    final String? savedTaluka = locationFilterProvider?.taluka;
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    final apiUrl = ApiConstant.totalTalukaPromoterGraphWithLocationByPromoterId(
      promoter!.id,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
      savedCountry,
      savedState,
      savedDistrict,
      savedTaluka,
    );
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    // log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }
  // dashboard card - Total District promoters

  static Future<List<Map<String, dynamic>>> getTotalDistrictPromotersGraphData({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
    LocationFilterProvider? locationFilterProvider,
  }) async {
    if (locationFilterProvider != null) {
      await locationFilterProvider.loadFilters();
    }

    final String? savedCountry = locationFilterProvider?.country;
    final String? savedState = locationFilterProvider?.state;
    final String? savedDistrict = locationFilterProvider?.district;
    final String? savedTaluka = locationFilterProvider?.taluka;
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    final apiUrl =
        ApiConstant.totalDistrictPromoterGraphWithLocationByPromoterId(
      promoter!.id,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
      savedCountry,
      savedState,
      savedDistrict,
      savedTaluka,
    );
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    // log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }

  // dashboard card - Total State Promoters

  static Future<List<Map<String, dynamic>>> getTotalStatePromotersGraphData({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
    LocationFilterProvider? locationFilterProvider,
  }) async {
    if (locationFilterProvider != null) {
      await locationFilterProvider.loadFilters();
    }

    final String? savedCountry = locationFilterProvider?.country;
    final String? savedState = locationFilterProvider?.state;
    final String? savedDistrict = locationFilterProvider?.district;
    final String? savedTaluka = locationFilterProvider?.taluka;
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    final apiUrl = ApiConstant.totalStatePromoterGraphWithLocationByPromoterId(
      promoter!.id,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
      savedCountry,
      savedState,
      savedDistrict,
      savedTaluka,
    );
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    // log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }

// dashboard revenue graph with location filter
  static Future<List<Map<String, dynamic>>> getTotalRevenueGraphWithLocation({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
    LocationFilterProvider? locationFilterProvider,
  }) async {
    if (locationFilterProvider != null) {
      await locationFilterProvider.loadFilters();
    }

    final String? savedCountry = locationFilterProvider?.country;
    final String? savedState = locationFilterProvider?.state;
    final String? savedDistrict = locationFilterProvider?.district;
    final String? savedTaluka = locationFilterProvider?.taluka;
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    // final apiUrl = ApiConstant.totalRevenueGraphByUserIdWithLocation(
    //   user!.id,
    //   startDate,
    //   endDate,
    //   isYear,
    //   isMonth,
    //   isWeek,
    //   savedCountry,
    //   savedState,
    //   savedDistrict,
    //   savedTaluka,
    // );
    final apiUrl = ApiConstant.totalIncentiveGraphWithLocationByUserId(
      user!.id,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
      savedCountry,
      savedState,
      savedDistrict,
      savedTaluka,
    );
    log(apiUrl);
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }

  // all promoter revenue bar graph
  static Future<List<Map<String, dynamic>>> getAllPromoterRevenueBarGraphData({
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    PromoterObject? promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    final apiUrl = ApiConstant.allPromotersRevenueByUserId(
      promoter!.id,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
    );
    //log('bar graph ==== $apiUrl');
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    //log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }

// revenue on promoter details page
  static Future<List<Map<String, dynamic>>> getTotalPromotersRevenueByUserId({
    String userId = '',
    bool isWeek = false,
    bool isMonth = false,
    bool isYear = false,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // User? user = await LocalSharePreferences.localSharePreferences.getUser();
    final apiUrl = ApiConstant.totalMoviesIncentive(
      userId,
      startDate,
      endDate,
      isYear,
      isMonth,
      isWeek,
    );
    final ApiHelper apiHelper = ApiHelper();
    final response = await apiHelper.getApi(apiUrl);
    // log(response.toString());
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        return List<Map<String, dynamic>>.from(json['data']);
      }
    }
    return [];
  }
}
