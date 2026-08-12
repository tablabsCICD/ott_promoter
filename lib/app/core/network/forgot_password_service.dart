import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/data/models/forgot_password_response.dart';

class ForgotPasswordService {
  ForgotPasswordService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Future<ForgotPasswordResponse> sendForgotPasswordOtp(String mobileNumber) =>
      _post(ApiConstant.forgotPassword(mobileNumber));

  Future<ForgotPasswordResponse> verifyForgotPasswordOtp({
    required String mobileNumber,
    required String otp,
  }) =>
      _post(ApiConstant.verifyForgotPasswordOtp(mobileNumber, otp));

  Future<ForgotPasswordResponse> resetForgotPassword({
    required String mobileNumber,
    required String username,
    required String password,
  }) =>
      _post(ApiConstant.resetForgotPassword(
        mobile: mobileNumber,
        username: username,
        password: password,
      ));

  Future<ForgotPasswordResponse> _post(Uri uri) async {
    try {
      // Do not log this URI: OTP/password values are query parameters in the
      // current backend contract.
      final response = await _client.post(uri, headers: const {
        'Accept': 'application/json'
      }).timeout(const Duration(seconds: 15));
      final body = response.body.trim().isEmpty
          ? <String, dynamic>{}
          : _decode(response.body);
      if (body.isEmpty &&
          response.statusCode >= 200 &&
          response.statusCode < 300) {
        throw const FormatException();
      }
      final message = _message(body, response.statusCode);
      final data = body['data'];
      final dataMap = data is Map ? Map<String, dynamic>.from(data) : null;
      final backendSuccess = body['success'] == true ||
          body['status'] == true ||
          body['status']?.toString().toLowerCase() == 'success';
      final success = response.statusCode >= 200 &&
          response.statusCode < 300 &&
          (backendSuccess ||
              (!body.containsKey('success') && !body.containsKey('status')));
      return ForgotPasswordResponse(
        success: success,
        message: message,
        username: (dataMap?['username'] ?? body['username'])?.toString(),
        statusCode: response.statusCode,
      );
    } on SocketException {
      return const ForgotPasswordResponse(
        success: false,
        message: 'No internet connection. Check your network and try again.',
      );
    } on TimeoutException {
      return const ForgotPasswordResponse(
        success: false,
        message: 'The request timed out. Please try again.',
      );
    } on FormatException {
      return const ForgotPasswordResponse(
        success: false,
        message:
            'The server returned an unexpected response. Please try again.',
      );
    } catch (_) {
      return const ForgotPasswordResponse(
        success: false,
        message: 'Something went wrong. Please try again.',
      );
    }
  }

  Map<String, dynamic> _decode(String value) {
    if (value.trim().isEmpty) throw const FormatException();
    final decoded = jsonDecode(value);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    throw const FormatException();
  }

  String _message(Map<String, dynamic> body, int statusCode) {
    final raw = body['message'] ?? body['error'] ?? body['errorMessage'];
    if (raw != null && raw.toString().trim().isNotEmpty) return raw.toString();
    if (statusCode == 429)
      return 'Too many requests. Please wait before requesting another OTP.';
    if (statusCode == 401)
      return 'This request is no longer authorized. Please start again.';
    if (statusCode == 403) return 'This password reset request is not allowed.';
    if (statusCode == 404) return 'No matching account was found.';
    if (statusCode == 409)
      return 'This OTP has expired or has already been used.';
    if (statusCode >= 500)
      return 'The server is unavailable. Please try again later.';
    return statusCode >= 200 && statusCode < 300
        ? 'Request completed successfully.'
        : 'Unable to complete the request. Please try again.';
  }

  void dispose() => _client.close();
}
