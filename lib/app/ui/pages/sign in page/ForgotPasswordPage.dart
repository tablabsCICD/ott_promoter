import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/network/forgot_password_service.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, this.initialMobileNumber = ''});
  final String initialMobileNumber;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _mobile;
  final _service = ForgotPasswordService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _mobile = TextEditingController(text: widget.initialMobileNumber);
  }

  @override
  void dispose() {
    _mobile.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final mobile = _mobile.text;
    final result = await _service.sendForgotPasswordOtp(mobile);
    if (!mounted) return;
    setState(() => _loading = false);
    CustomToast.show(context, result.message, isSuccess: result.success);
    if (result.success) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ForgotPasswordOtpPage(
            mobileNumber: mobile,
            initialUsername: result.username,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _AuthShell(
        title: 'Forgot Password',
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                  'Enter your registered mobile number to receive an OTP.'),
              const SizedBox(height: 20),
              TextFormField(
                controller: _mobile,
                autofocus: true,
                enabled: !_loading,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumber],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10)
                ],
                decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    hintText: '10-digit mobile number',
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder()),
                validator: _mobileValidator,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 20),
              _SubmitButton(
                  label: 'Send OTP', loading: _loading, onPressed: _submit),
            ],
          ),
        ),
      );
}

class ForgotPasswordOtpPage extends StatefulWidget {
  const ForgotPasswordOtpPage(
      {super.key, required this.mobileNumber, this.initialUsername});
  final String mobileNumber;
  final String? initialUsername;

  @override
  State<ForgotPasswordOtpPage> createState() => _ForgotPasswordOtpPageState();
}

class _ForgotPasswordOtpPageState extends State<ForgotPasswordOtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  final _service = ForgotPasswordService();
  Timer? _timer;
  int _seconds = 60;
  bool _loading = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setStateIfMounted(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_seconds <= 1) {
        timer.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  void setStateIfMounted(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  Future<void> _verify() async {
    if (_loading || _resending || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final result = await _service.verifyForgotPasswordOtp(
        mobileNumber: widget.mobileNumber, otp: _otp.text);
    _otp.clear();
    if (!mounted) return;
    setState(() => _loading = false);
    CustomToast.show(context, result.message, isSuccess: result.success);
    if (result.success) {
      _timer?.cancel();
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _ResetForgotPasswordPage(
            verification: _VerifiedResetRequest(
              mobileNumber: widget.mobileNumber,
              username: result.username ??
                  widget.initialUsername ??
                  widget.mobileNumber,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _resend() async {
    if (_seconds != 0 || _resending || _loading) return;
    setState(() => _resending = true);
    final result = await _service.sendForgotPasswordOtp(widget.mobileNumber);
    if (!mounted) return;
    setState(() => _resending = false);
    CustomToast.show(context, result.message, isSuccess: result.success);
    if (result.success) {
      _otp.clear();
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.clear();
    _otp.dispose();
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuthShell(
        title: 'Verify OTP',
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                  'Enter the OTP sent to ${_maskMobile(widget.mobileNumber)}.'),
              const SizedBox(height: 20),
              Semantics(
                label: 'Six digit OTP',
                textField: true,
                child: TextFormField(
                  controller: _otp,
                  autofocus: true,
                  enabled: !_loading && !_resending,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6)
                  ],
                  decoration: const InputDecoration(
                      labelText: 'OTP',
                      hintText: '6-digit OTP',
                      prefixIcon: Icon(Icons.password),
                      border: OutlineInputBorder()),
                  validator: (value) => RegExp(r'^\d{6}$').hasMatch(value ?? '')
                      ? null
                      : 'Enter the complete 6-digit OTP',
                  onFieldSubmitted: (_) => _verify(),
                ),
              ),
              const SizedBox(height: 20),
              _SubmitButton(
                  label: 'Verify OTP', loading: _loading, onPressed: _verify),
              const SizedBox(height: 12),
              TextButton(
                onPressed:
                    _seconds == 0 && !_resending && !_loading ? _resend : null,
                child: _resending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_seconds == 0
                        ? 'Resend OTP'
                        : 'Resend OTP in ${_seconds}s'),
              ),
              TextButton.icon(
                  onPressed: _loading || _resending
                      ? null
                      : () => Navigator.pop(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit mobile number')),
            ],
          ),
        ),
      );
}

class _VerifiedResetRequest {
  const _VerifiedResetRequest(
      {required this.mobileNumber, required this.username});
  final String mobileNumber;
  final String username;
}

class _ResetForgotPasswordPage extends StatefulWidget {
  const _ResetForgotPasswordPage({required this.verification});
  final _VerifiedResetRequest verification;

  @override
  State<_ResetForgotPasswordPage> createState() =>
      _ResetForgotPasswordPageState();
}

class _ResetForgotPasswordPageState extends State<_ResetForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _service = ForgotPasswordService();
  bool _hidePassword = true;
  bool _hideConfirm = true;
  bool _loading = false;

  Future<void> _reset() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final result = await _service.resetForgotPassword(
      mobileNumber: widget.verification.mobileNumber,
      username: widget.verification.username,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.success) {
      CustomToast.show(context, result.message, isSuccess: false);
      return;
    }
    _clearSensitiveFields();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Password Reset Successful'),
        content: Text(result.message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Continue to Login'))
        ],
      ),
    );
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  void _clearSensitiveFields() {
    _password.clear();
    _confirm.clear();
  }

  @override
  void dispose() {
    _clearSensitiveFields();
    _password.dispose();
    _confirm.dispose();
    _service.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'New password is required';
    if (value != value.trim())
      return 'Leading or trailing spaces are not allowed';
    if (value.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Include an uppercase letter';
    if (!RegExp(r'[a-z]').hasMatch(value)) return 'Include a lowercase letter';
    if (!RegExp(r'\d').hasMatch(value)) return 'Include a number';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(value))
      return 'Include a special character';
    return null;
  }

  @override
  Widget build(BuildContext context) => _AuthShell(
        title: 'Reset Password',
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _password,
                autofocus: true,
                enabled: !_loading,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                    labelText: 'New Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                        tooltip:
                            _hidePassword ? 'Show password' : 'Hide password',
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                        icon: Icon(_hidePassword
                            ? Icons.visibility_off
                            : Icons.visibility))),
                validator: _validatePassword,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirm,
                enabled: !_loading,
                obscureText: _hideConfirm,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                        tooltip:
                            _hideConfirm ? 'Show password' : 'Hide password',
                        onPressed: () =>
                            setState(() => _hideConfirm = !_hideConfirm),
                        icon: Icon(_hideConfirm
                            ? Icons.visibility_off
                            : Icons.visibility))),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Confirm password is required';
                  if (value != value.trim())
                    return 'Leading or trailing spaces are not allowed';
                  if (value != _password.text) return 'Passwords do not match';
                  return null;
                },
                onFieldSubmitted: (_) => _reset(),
              ),
              const SizedBox(height: 20),
              _SubmitButton(
                  label: 'Reset Password',
                  loading: _loading,
                  onPressed: _reset),
            ],
          ),
        ),
      );
}

class _AuthShell extends StatelessWidget {
  const _AuthShell({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  20, 24, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    SizedBox(
                        height: 90,
                        child: Image.asset(ImageConstant.logo,
                            fit: BoxFit.contain)),
                    const SizedBox(height: 24),
                    Card(
                        elevation: 6,
                        child: Padding(
                            padding: const EdgeInsets.all(24), child: child)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton(
      {required this.label, required this.loading, required this.onPressed});
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14)),
          child: loading
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : Text(label),
        ),
      );
}

String? _mobileValidator(String? value) {
  if (value == null || value.isEmpty) return 'Mobile number is required';
  if (!RegExp(r'^\d{10}$').hasMatch(value)) return 'Enter exactly 10 digits';
  return null;
}

String _maskMobile(String mobile) =>
    mobile.length == 10 ? '******${mobile.substring(6)}' : mobile;
