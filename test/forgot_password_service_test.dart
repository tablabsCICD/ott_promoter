import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:promoter_ott/app/core/network/forgot_password_service.dart';

void main() {
  test('send OTP uses POST with encoded query parameters and no auth',
      () async {
    late http.Request captured;
    final service = ForgotPasswordService(
      client: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OTP sent',
            'data': {'username': 'verified-user'},
          }),
          200,
        );
      }),
    );
    final result = await service.sendForgotPasswordOtp('9876543210');
    expect(captured.method, 'POST');
    expect(captured.url.scheme, 'https');
    expect(captured.url.queryParameters['mobileNumber'], '9876543210');
    expect(captured.headers.containsKey('authorization'), isFalse);
    expect(result.success, isTrue);
    expect(result.message, 'OTP sent');
    expect(result.username, 'verified-user');
    service.dispose();
  });

  test('preserves a backend error message', () async {
    final service = ForgotPasswordService(
      client: MockClient((_) async => http.Response(
            jsonEncode({'success': false, 'message': 'OTP expired'}),
            409,
          )),
    );
    final result = await service.verifyForgotPasswordOtp(
      mobileNumber: '9876543210',
      otp: '000000',
    );
    expect(result.success, isFalse);
    expect(result.message, 'OTP expired');
    service.dispose();
  });

  test('maps 429 and malformed responses to safe messages', () async {
    var calls = 0;
    final service = ForgotPasswordService(
      client: MockClient((_) async {
        calls++;
        return calls == 1
            ? http.Response(jsonEncode(<String, dynamic>{}), 429)
            : http.Response('not-json', 500);
      }),
    );
    final limited = await service.sendForgotPasswordOtp('9876543210');
    final malformed = await service.sendForgotPasswordOtp('9876543210');
    expect(limited.message, contains('wait'));
    expect(malformed.message, contains('unexpected response'));
    service.dispose();
  });
}
