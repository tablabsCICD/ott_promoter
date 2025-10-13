import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/response/TicketRaisedResponse.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'dart:convert';

class TicketRaisedProvider extends ChangeNotifier {
  List<TicketRaised> _tickets = [];
  bool _isLoading = false;
  String? _error;

  List<TicketRaised> get tickets => _tickets;
  bool get isLoading => _isLoading;
  String? get error => _error;

// get tickets
  Future<void> fetchTickets(bool isResolved) async {
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final String apiUrl =
          ApiConstant.getTicketRaisedForPromoter(user!.id, isResolved);
      //log("ticket raised== $apiUrl");
      final ApiHelper apiHelper = ApiHelper();
      final response = await apiHelper.getApi(apiUrl);

      // Parse response.body correctly
      final data = jsonDecode(response.body);
      final List<dynamic> rawList = data['data']['TicketRaised'] ?? [];

      _tickets = rawList.map((e) => TicketRaised.fromJson(e)).toList();
      //log('Fetched tickets: $_tickets');
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // update tickets
  Future<void> toggleResolvedStatus(int ticketId, bool isResolved) async {
    try {
      final apiHelper = ApiHelper();
      final url =
          ApiConstant.updateTicketStatus(ticketId); // Create this method
      await apiHelper.putApiWithBody(url, {
        "isResolved": isResolved,
      });
      // await fetchTickets(
      //     _filter == 'Solved'); // refresh list based on current filter
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      //log(e.toString());
    }
  }

  // add ticket
  Future<void> addTicket({
    required String description,
    String? feedback,
    String? topic,
    String? image,
  }) async {
    try {
      User? user = await LocalSharePreferences.localSharePreferences.getUser();
      if (user == null) throw Exception("User not found");

      final apiHelper = ApiHelper();
      final url = ApiConstant.addTicket;

      final ticketPayload = {
        "date": DateTime.now().toIso8601String(),
        "description": description,
        "email": user.emailId,
        "feedback": feedback ?? '',
        "image": image,
        "isResolved": false,
        "mobileNumber": user.mobileNumber ?? user.emailId, // fallback
        "tickedId": null,
        "topic": topic ?? '',
        "userId": user.id,
      };

      await apiHelper.postApiWithBody(url, ticketPayload);

      // Optionally refresh the ticket list
      // await fetchTickets(_filter == 'Solved');
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clear() {
    _tickets = [];
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
