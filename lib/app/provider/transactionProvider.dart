import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/response/graphResponse.dart';
import 'package:promoter_ott/data/models/response/userTransactionResponse.dart';
import '../core/constant/api_constant.dart';
import '../core/network/api_helper.dart';
import '../widgets/show_toast.dart';
import '../ui/pages/transaction page/TransactionPage.dart';

class TransactionProvider extends ChangeNotifier {
  TransactionProvider() {
    searchController.addListener(filterData);
  }

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  TextEditingController searchController = TextEditingController();

  bool isYear = false;
  bool isMonth = true;
  bool isWeek = false;

  bool isLoadingChart = false;
  bool isLoadingTransactions = false;

  List<TransactionChartData> chartData = [];

  void _resetFilters() {
    isYear = false;
    isMonth = false;
    isWeek = false;
  }

  Future<void> fetchTransactionGraph(int selectedTimeRange) async {
    final user = await LocalSharePreferences.localSharePreferences.getUser();
    if (user == null) {
      showToast("User not found");
      return;
    }

    isLoadingChart = true;
    notifyListeners();

    _resetFilters();
    if (selectedTimeRange == 0) {
      isWeek = true;
    } else if (selectedTimeRange == 1) {
      isMonth = true;
    } else {
      isYear = true;
    }

    final apiUrl = ApiConstant.transactionRevenueGraph(
      user.id,
      startDateController.text,
      endDateController.text,
      isYear,
      isMonth,
      isWeek,
    );

    try {
      final response = await ApiHelper().getApi(apiUrl);
      final responseBody = json.decode(response.body);

      final chartResponse = GraphResponse.fromJson(responseBody);
      if (chartResponse.success == true) {
        chartData = chartResponse.data!.map((data) {
          return TransactionChartData(
            data.label ?? '',
            (data.value is int)
                ? (data.value as int).toDouble()
                : data.value as double?,
          );
        }).toList();
      } else {
        //log(chartResponse.message ?? 'Failed to fetch graph data');
      }
    } catch (error) {
      //log("Error fetching transaction graph: $error");
      showToast("Error fetching graph data");
    } finally {
      isLoadingChart = false;
      notifyListeners();
    }
  }

  List<UserTransactionData> _userTransactionList = [];
  List<UserTransactionData> get userTransactionList => _userTransactionList;

  List<UserTransactionData> _filteredUserTransactionList = [];
  List<UserTransactionData> get filteredUserTransactionList =>
      _filteredUserTransactionList;

  Future<void> fetchUserTransactions(String search) async {
    final user = await LocalSharePreferences.localSharePreferences.getUser();
    if (user == null) {
      showToast("User not found");
      return;
    }

    isLoadingTransactions = false; //true;
    notifyListeners();

    final apiUrl = ApiConstant.userTransactionApi(user.id, search);
    //log('1=====  $apiUrl');
    try {
      final response = await ApiHelper().getApi(apiUrl);
      //log('2=====  ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final userTransactionResponse =
            UserTransactionResponse.fromJson(responseBody);
        //log('3=====  ${userTransactionResponse}');

        if (userTransactionResponse.success == true &&
            userTransactionResponse.data != null) {
          _userTransactionList = userTransactionResponse.data!;
          _filteredUserTransactionList = _userTransactionList;
        } else {
          showToast(userTransactionResponse.message ?? 'No data found');
        }
      } else {
        throw Exception(
            'Failed to fetch transactions. Status code: ${response.statusCode}');
      }
    } catch (error) {
      showToast("Error fetching user transactions");
    } finally {
      isLoadingTransactions = false;
      notifyListeners();
    }
  }

  void filterData() {
    fetchUserTransactions(searchController.text);
  }
}
