import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/widgets/show_toast.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/data/models/request/promoter_request.dart';
import 'package:promoter_ott/data/models/request/save_promoter_request.dart';
import 'package:promoter_ott/data/models/request/save_promoter_with_user_request.dart';
import 'package:promoter_ott/data/models/response/addPromoterResponse.dart';
import 'package:promoter_ott/data/models/response/getAllPromoterResponse.dart';
import 'package:promoter_ott/data/models/response/promoters_by_status.dart';
import 'package:promoter_ott/data/models/response/reportingPromoterResponse.dart';

// ignore: constant_identifier_names
enum PromoterLevel { National, State, District, Taluka, Influencer }

class PromoterProvider extends ChangeNotifier {
  PromoterLevel _currentLevel;

  PromoterProvider(this._currentLevel);

  PromoterLevel get currentLevel => _currentLevel;

  void updateLevel(PromoterLevel newLevel) {
    if (_currentLevel != newLevel) {
      _currentLevel = newLevel;
      notifyListeners();
    }
  }

  String getCurrentLevel() {
    return _currentLevel.toString().split('.').last;
  }

  PromoterRequest? _promoterRequest;
  bool _isLoading = false;
  String? _errorMessage;

  PromoterRequest? get promoterRequest => _promoterRequest;
  Cast? get promoter => _promoterRequest?.data?.cast;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<PromoterObject> _promoters = [];
  List<PromoterObject> _filteredPromoters = [];
  List<PromoterObject> _filteredPromotersByStatus = [];
  PromoterObject promoters = PromoterObject();
  PromoterObject _selectedPromoter = PromoterObject();

  List<PromoterObject> get promoterList => _promoters;
  List<PromoterObject> get filteredPromoters => _filteredPromoters;
  List<PromoterObject> get filteredPromotersByStatus =>
      _filteredPromotersByStatus;
  PromoterObject? get promoterObj => promoters;
  PromoterObject? get selectedPromoter => _selectedPromoter;
  final TextEditingController searchController = TextEditingController();

  setSelectedPromoter(PromoterObject promoter) {
    _selectedPromoter = promoter;
    searchController.clear();
    notifyListeners();
  }

  // add promoter
  Future<void> createPromoters(SavePromoterRequest promoter) async {
    String apiUrl = ApiConstant.savePromoter;
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.postApiWithBody(apiUrl, promoter.toJson());
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        AddPromoterResponse addUserResponse =
            AddPromoterResponse.fromJson(responseBody);
        if (addUserResponse.success == true) {
          if (addUserResponse.data != null) {
            _promoters.add(addUserResponse.data!.promoterObject!);
            _filteredPromoters = _promoters;
            showToast(addUserResponse.message!);
            await fetchPromoters();
            notifyListeners();
          } else {
            debugPrint("empty data: ${addUserResponse.message}");
            showToast(addUserResponse.message!);
          }
        } else {
          debugPrint("Error: ${addUserResponse.message}");
          showToast(addUserResponse.message!);
        }
      } else if (response.statusCode == 400) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        AddPromoterResponse addUserResponse =
            AddPromoterResponse.fromJson(responseBody);
        showToast(addUserResponse.message!);
      } else {
        throw Exception(
            'Failed to add promoter. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while adding promoter.');
    }
  }

  // add promoter with user
  Future<Map<String, dynamic>> createPromotersWithUser(
      SavePromoterWithUserRequest promoter) async {
    String apiUrl = ApiConstant.savePromoterWithUserNew;
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.postApiWithBody(apiUrl, promoter.toJson());
      debugPrint(
          'createPromotersWithUser status=${response.statusCode}, body=${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        AddPromoterResponse addUserResponse =
            AddPromoterResponse.fromJson(responseBody);
        if (addUserResponse.success != false) {
          if (addUserResponse.data?.promoterObject != null) {
            _promoters.add(addUserResponse.data!.promoterObject!);
            _filteredPromoters = _promoters;
          }
          try {
            await fetchPromoters();
          } catch (error) {
            debugPrint("Failed to refresh promoters after add: $error");
          }
          notifyListeners();
          return {
            'success': true,
            'message': addUserResponse.message ?? 'Promoter saved successfully'
          };
        } else {
          debugPrint("Error: ${addUserResponse.message}");
          return {
            'success': false,
            'message': addUserResponse.message ?? 'Failed to save promoter'
          };
        }
      } else if (response.statusCode == 400) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        AddPromoterResponse addUserResponse =
            AddPromoterResponse.fromJson(responseBody);
        return {
          'success': false,
          'message': addUserResponse.message ?? 'Invalid request'
        };
      } else {
        return {
          'success': false,
          'message':
              'Failed to add promoter. Status code: ${response.statusCode}'
        };
      }
    } catch (error) {
      debugPrint("Error: $error");
      return {
        'success': false,
        'message': 'An error occurred while adding promoter: $error'
      };
    }
  }

  String stateCount = '0',
      countryCount = '0',
      districtCount = '0',
      talukaCount = '0',
      influencerCount = '0';

  Future<void> fetchPromoters() async {
    String apiUrl = ApiConstant.getAllPromoter;
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.getApi(apiUrl);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        GetAllPromoterResponse getAllPromotersResponse =
            GetAllPromoterResponse.fromJson(responseBody);

        if (getAllPromotersResponse.success == true) {
          if (getAllPromotersResponse.data != null) {
            _promoters.clear();
            _filteredPromoters.clear();
            _promoters = getAllPromotersResponse.data!.promoters!;
            _filteredPromoters.addAll(_promoters);

            // Count promoters by level
            int state = 0, country = 0, taluka = 0, district = 0, influencer = 0;

            for (var promoter in _promoters) {
              switch (promoter.level) {
                case 'State':
                  state++;
                  break;
                case 'National':
                  country++;
                  break;
                case 'Taluka':
                  taluka++;
                  break;
                case 'District':
                  district++;
                  break;
                case 'Influencer':
                  influencer++;
                  break;
                default:
                  break;
              }
            }

            // Convert counts to string
            stateCount = state.toString();
            countryCount = country.toString();
            talukaCount = taluka.toString();
            districtCount = district.toString();
            influencerCount = influencer.toString();
            notifyListeners();
          } else {
            debugPrint("empty list: ${getAllPromotersResponse.message}");
          }
        } else {
          debugPrint("Error: ${getAllPromotersResponse.message}");
        }
      } else {
        throw Exception(
            'Failed to fetch promoters. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while fetching promoters.');
    }
  }

  // Fetch promoters by specific level (e.g. Influencer)
  Future<void> fetchPromotersByLevel(String level) async {
    String apiUrl = ApiConstant.getPromotersByLevel(level);
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.getApi(apiUrl);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        GetAllPromoterResponse getAllPromotersResponse =
            GetAllPromoterResponse.fromJson(responseBody);

        if (getAllPromotersResponse.success == true &&
            getAllPromotersResponse.data != null) {
          _promoters = getAllPromotersResponse.data!.promoters ?? [];
          _filteredPromoters = List.from(_promoters);
          notifyListeners();
        }
      }
    } catch (error) {
      debugPrint("Error fetching promoters by level ($level): $error");
    }
  }

  /// Get Users By User Referral Code
  List<User> _usersByPromoterCode = [];
  List<User> get usersByPromoterCode => _usersByPromoterCode;

  String? refer, revenue, incentive;

  Future<void> getUsersByUserReferalCode(String code) async {
    String myUrl = ApiConstant.getUsersByPromoterCode(code);
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.getApi(myUrl);

      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);

        List<User> userList = (responseBody["data"]["Users"] as List)
            .map((userJson) => User.fromJson(userJson))
            .toList();

        _usersByPromoterCode = userList;
        refer = responseBody["data"]["userCount"]?.toString();
        incentive = responseBody["data"]["TotalRevenueOfPromoter"]?.toString();
        revenue = responseBody["data"]["totalViewRevenueEarned"]?.toString();

        notifyListeners();
      } else {
        throw Exception(
            'Failed to fetch users by referral code. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception(
          'An error occurred while fetching users by referral code.');
    }
  }

  List<PromoterObject> _promotersByPromoterCode = [];
  List<PromoterObject> get promotersByPromoterCode => _promotersByPromoterCode;

  Future<void> getPromotersByUserReferalCode(String code) async {
    final String url = ApiConstant.getPromotersByPromoterCode(code);
    final ApiHelper apiHelper = ApiHelper();

    try {
      final response = await apiHelper.getApi(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);

        final bool success = responseBody['success'] ?? false;
        final String message = responseBody['message'] ?? 'Unknown error';

        if (success) {
          final List<dynamic> promoterJsonList =
              responseBody['data']?['Promoter'] ?? [];
          _promotersByPromoterCode =
              promoterJsonList.map((e) => PromoterObject.fromJson(e)).toList();

          notifyListeners();
        } else {
          showToast("Something went wrong! $message");
        }
      } else {
        throw Exception(
            'Failed to fetch promoters. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error in getPromotersByUserReferalCode: $error");
      throw Exception('An error occurred while fetching promoters.');
    }
  }

  List<User> users = [];
  List<User> get userList => users;

  Future<void> fetchUsers() async {
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    if (user?.refferCode == null) return;
    String apiUrl = ApiConstant.getUsersByPromoterCode(user!.refferCode);

    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.getApi(apiUrl);

      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);

        List<User> userList = (responseBody["data"]["Users"] as List)
            .map((userJson) => User.fromJson(userJson))
            .toList();

        users = userList;
        refer = responseBody["data"]["userCount"]?.toString();
        incentive = responseBody["data"]["TotalRevenueOfPromoter"]?.toString();
        revenue = responseBody["data"]["totalViewRevenueEarned"]?.toString();

        notifyListeners();
      } else {
        throw Exception(
            'Failed to fetch users by referral code. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while fetching users.');
    }
  }

  List<PromotersList> _reportingPromoters = [];
  List<PromotersList> get reportingPromoters => _reportingPromoters;

  Future<void> getReportingPromoters(String level, String location) async {
    String myUrl = ApiConstant.reportingPromoterApi(level, location);
    ApiHelper apiHelper = ApiHelper();
    debugPrint(
        'getReportingPromoters called: level=$level, location="$location", url=$myUrl');
    try {
      var response = await apiHelper.getApi(myUrl);
      debugPrint(
          'getReportingPromoters response status=${response.statusCode}');
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        ReportingPromotersResponse reportingPromotersResponse =
            ReportingPromotersResponse.fromJson(responseBody);
        if (reportingPromotersResponse.success == true) {
          if (reportingPromotersResponse.data!.promotersList != null) {
            _reportingPromoters.clear();
            _reportingPromoters =
                reportingPromotersResponse.data!.promotersList!;
            debugPrint(
                'getReportingPromoters loaded ${_reportingPromoters.length} promoters');
          }
        } else {
          showToast(
              "Something went wrong! ${reportingPromotersResponse.message}");
        }
        notifyListeners();
      } else {
        throw Exception(
            'Failed to fetch users by referral code. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while fetching users status.');
    }
  }

  PromoterObject? _promoter;
  String? _error;

  PromoterObject? get promoterByPromoterId => _promoter;
  String? get error => _error;

  Future<void> fetchPromoterById(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final url = ApiConstant.getPromoterByPromoterId(id);
    ApiHelper apiHelper = ApiHelper();

    try {
      final response = await apiHelper.getApi(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _promoter = PromoterObject.fromJson(data['data']['cast']);
      } else {
        _error = 'Failed to fetch promoter';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchPromotersByStatus(String status) async {
    String apiUrl = ApiConstant.getPromoterByStatus(status);
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.getApi(apiUrl);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        PromotersByStatus getAllPromotersResponse =
            PromotersByStatus.fromJson(responseBody);
        if (getAllPromotersResponse.success == true) {
          final promoters = getAllPromotersResponse.data?.cast;
          if (promoters != null) {
            if (status == "PENDING") {
              _filteredPromotersByStatus = List<PromoterObject>.from(promoters);
            } else {
              _filteredPromoters = List<PromoterObject>.from(promoters);
            }
            notifyListeners();
          } else {
            debugPrint("empty list: ${getAllPromotersResponse.message}");
          }
        } else {
          debugPrint("Error: ${getAllPromotersResponse.message}");
        }
      } else {
        throw Exception(
            'Failed to fetch promoters. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while fetching promoters.');
    }
  }

  Future<void> changePromoterStatus(
      String status, int id, BuildContext context) async {
    String apiUrl = ApiConstant.changePromoterStatus(status, id);
    ApiHelper apiHelper = ApiHelper();
    try {
      var response = await apiHelper.putApi(apiUrl);
      debugPrint("response::: " + response.body);
      if (response.statusCode == 200) {
        _filteredPromotersByStatus.removeWhere((promoter) => promoter.id == id);
        _filteredPromoters.removeWhere((promoter) => promoter.id == id);
        notifyListeners();
        Navigator.pop(context);
      } else {
        throw Exception(
            'Failed to $status. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while changing status.');
    }
  }

  Future<void> deletePromoters(int id, context) async {
    String apiUrl = ApiConstant.deletePromoterById(id);
    ApiHelper apiHelper = ApiHelper();
    try {
      var response = await apiHelper.deleteApi(apiUrl);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        if (responseBody['success'] == true) {
          _filteredPromoters.removeWhere((user) => user.id == id);
          _filteredPromotersByStatus.removeWhere((user) => user.id == id);
          notifyListeners();
        } else {
          debugPrint("Error: ${responseBody['message']}");
        }
      } else {
        throw Exception(
            'Failed to delete user. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while delete user.');
    }
  }
}
