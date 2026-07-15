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
  bool _isSubmitting = false;
  String? _error;
  bool _lastIsResolved = false;

  List<TicketRaised> get tickets => _tickets;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

// get tickets
  Future<bool> fetchTickets(bool isResolved, {bool showLoading = true}) async {
    _lastIsResolved = isResolved;
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    if (showLoading) _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (user?.id == null) throw Exception('User not found');
      final String apiUrl =
          ApiConstant.getTicketRaisedForPromoter(user!.id, isResolved);
      //log("ticket raised== $apiUrl");
      final ApiHelper apiHelper = ApiHelper();
      final response = await apiHelper.getApi(apiUrl);
      if (response.statusCode != 200) {
        throw Exception('Unable to load support tickets');
      }

      // Parse response.body correctly
      final data = jsonDecode(response.body);
      final List<dynamic> rawList = data['data']['TicketRaised'] ?? [];

      _tickets = rawList.map((e) => TicketRaised.fromJson(e)).toList();
      //log('Fetched tickets: $_tickets');
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      if (showLoading) _isLoading = false;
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
  Future<TicketCreationResult> addTicket({
    required String description,
    String? feedback,
    String? topic,
    String? image,
  }) async {
    if (_isSubmitting) {
      return const TicketCreationResult(
        created: false,
        listRefreshed: false,
        message: 'Ticket submission is already in progress.',
      );
    }
    _isSubmitting = true;
    _error = null;
    notifyListeners();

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

      final response = await apiHelper.postApiWithBody(url, ticketPayload);
      Map<String, dynamic>? responseBody;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          responseBody = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}

      final backendSuccess = responseBody?['success'];
      if ((response.statusCode != 200 && response.statusCode != 201) ||
          backendSuccess == false) {
        throw Exception(
          responseBody?['message']?.toString() ?? 'Unable to create ticket.',
        );
      }

      final refreshed =
          await fetchTickets(_lastIsResolved, showLoading: false);
      return TicketCreationResult(
        created: true,
        listRefreshed: refreshed,
        message: responseBody?['message']?.toString() ??
            'Support ticket created successfully.',
      );
    } catch (e) {
      _error = e.toString();
      return TicketCreationResult(
        created: false,
        listRefreshed: false,
        message: _cleanError(e),
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String _cleanError(Object error) {
    final message = error.toString();
    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : message;
  }

  void clear() {
    _tickets = [];
    _error = null;
    _isLoading = false;
    _isSubmitting = false;
    notifyListeners();
  }
}

class TicketCreationResult {
  final bool created;
  final bool listRefreshed;
  final String message;

  const TicketCreationResult({
    required this.created,
    required this.listRefreshed,
    required this.message,
  });
}
