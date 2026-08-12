class ForgotPasswordResponse {
  const ForgotPasswordResponse({
    required this.success,
    required this.message,
    this.username,
    this.statusCode,
  });

  final bool success;
  final String message;
  final String? username;
  final int? statusCode;
}
