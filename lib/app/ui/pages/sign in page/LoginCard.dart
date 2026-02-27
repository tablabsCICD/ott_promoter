import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:promoter_ott/app/config/routes/routes.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/RegisterPage.dart';
import 'package:provider/provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginCard extends StatefulWidget {
  final String? initialMobileNumber;
  final bool autoOpenOtp;

  const LoginCard({
    super.key,
    this.initialMobileNumber,
    this.autoOpenOtp = false,
  });

  @override
  State<LoginCard> createState() => _LoginCardState();
}

class _LoginCardState extends State<LoginCard> {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool otpSent = false;
  bool isLoading = false;
  bool _readOnly = false;

  String selectedCode = '+91';

  @override
  void initState() {
    _initializePromoterLevel();
    final initialMobile = widget.initialMobileNumber?.trim() ?? '';
    if (initialMobile.isNotEmpty) {
      _mobileController.text = initialMobile;
    }
    if (widget.autoOpenOtp && initialMobile.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendOtpAndOpenScreen(initialMobile);
      });
    }
    super.initState();
  }

  Future<void> _initializePromoterLevel() async {
    final promoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();

    if (promoter != null && promoter.level != null) {
      final promoterLevel = _getPromoterLevelEnum(promoter.level!);

      if (promoterLevel != null) {
        // Update Provider
        Provider.of<PromoterProvider>(context, listen: false)
            .updateLevel(promoterLevel);

        // Store level in SharedPreferences as a string
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('promoterLevel', promoter.level!);
      }
    }
  }

  PromoterLevel? _getPromoterLevelEnum(String level) {
    switch (level.toLowerCase()) {
      case 'national':
        return PromoterLevel.National;
      case 'state':
        return PromoterLevel.State;
      case 'district':
        return PromoterLevel.District;
      case 'taluka':
        return PromoterLevel.Taluka;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: ResponsiveWidget.isMobile(context) ? 90 : 150,
                  child: Hero(
                    tag: "logo",
                    child: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(25),
                      child: Image.asset(
                        ImageConstant.logo,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 60,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Card(
                    elevation: 6,
                    color: theme.cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (otpSent) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  LoginCard()));
                                    },
                                    icon: Icon(
                                      Icons.arrow_back_ios_new_sharp,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            Text(
                              'Login',
                              style: TextStyle(
                                color: theme.primaryColor,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 15),

                            // Phone number row
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Text(
                                    'Mobile Number',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            IntlPhoneField(
                              cursorColor: theme.primaryColor,
                              controller: _mobileController,
                              keyboardType: TextInputType.phone,
                              readOnly: _readOnly,
                              pickerDialogStyle: PickerDialogStyle(
                                backgroundColor: theme.cardColor,
                                searchFieldCursorColor: theme.primaryColor,
                                countryNameStyle:
                                    TextStyle(color: theme.canvasColor),
                                countryCodeStyle:
                                    TextStyle(color: theme.canvasColor),
                                searchFieldInputDecoration: InputDecoration(
                                    filled: true,
                                    fillColor: theme.cardColor,
                                    hintText:
                                        'Search by country name and code ..',
                                    hintStyle: const TextStyle(fontSize: 14),
                                    // Border properties for search in dropdown
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                          color: Colors.grey[
                                              400]!), // Default border color
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                          color: Colors.grey[
                                              400]!), // Border color when enabled
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                          color: theme.primaryColor,
                                          width:
                                              2), // Border color when focused
                                    ),
                                    prefixIcon: Icon(Icons.search)),
                              ),

                              decoration: InputDecoration(
                                filled: true,

                                fillColor: theme.cardColor,

                                hintText: 'Enter mobile number',
                                hintStyle: const TextStyle(fontSize: 14),
                                // Border properties
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(
                                      color: Colors
                                          .grey[400]!), // Default border color
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(
                                      color: Colors.grey[
                                          400]!), // Border color when enabled
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(
                                      color: theme.primaryColor,
                                      width: 2), // Border color when focused
                                ),
                              ),
                              initialCountryCode: 'IN', // Default to India
                              validator: (phone) {
                                if (phone == null || phone.number.isEmpty) {
                                  return 'Please enter a valid mobile number';
                                }

// Allow only digits (0-9), no alphabets or special characters
                                final RegExp digitRegex = RegExp(r'^[0-9]+$');
                                if (!digitRegex.hasMatch(phone.number)) {
                                  return 'Mobile number should contain only digits';
                                }

// Example length validation (10 digits for India)
                                if (phone.number.length != 10) {
                                  return 'Mobile number must be 10 digits long';
                                }

                                return null; // valid number
                              },
                              //invalidNumberMessage: 'Invalid Number',
                              style: const TextStyle(fontSize: 16),
                              dropdownIconPosition: IconPosition.trailing,
                              showDropdownIcon: true,
                            ),

                            // CustomTextField(
                            //   controller: _mobileController,
                            //   hintText: 'Enter mobile number',
                            //   label: 'Mobile Number',
                            //   textInputType: TextInputType.phone,
                            //   isPhoneNumber: true,
                            //   isValidator: true,
                            // ),
                            const SizedBox(height: 10),

                            /// OTP input
                            if (otpSent) ...[
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Enter OTP',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: theme.textTheme.bodyLarge?.color,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              PinCodeTextField(
                                cursorColor: theme.primaryColor,
                                appContext: context,
                                length: 6,
                                controller: _otpController,
                                keyboardType: TextInputType.number,
                                animationType: AnimationType.fade,
                                pinTheme: PinTheme(
                                  shape: PinCodeFieldShape.box,
                                  borderRadius: BorderRadius.circular(8),
                                  fieldHeight: 50,
                                  fieldWidth: ResponsiveWidget.isMobile(context)
                                      ? 40
                                      : 45,
                                  activeFillColor: theme.cardColor,
                                  selectedFillColor: theme.cardColor,
                                  inactiveFillColor: theme.cardColor,
                                  activeColor: theme.primaryColor,
                                  selectedColor: theme.primaryColor,
                                  inactiveColor: Colors.grey[400]!,
                                ),
                                backgroundColor: theme.cardColor,
                                enableActiveFill: true,
                                onChanged: (_) {},
                              ),
                              const SizedBox(height: 20),
                            ],

                            /// Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _handleLoginOrOtp,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.primaryColor,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        otpSent ? 'Verify OTP' : 'Send OTP',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            otpSent
                                ? SizedBox()
                                : GestureDetector(
                                    onTap: () {
                                      showCupertinoDialog(
                                        context: context,
                                        builder: (context) =>
                                            CupertinoAlertDialog(
                                          title: const Text(
                                              'Register New Account'),
                                          content: Column(
                                            children: [
                                              SizedBox(
                                                height: 10,
                                              ),
                                              Text(
                                                'Please keep the following documents ready:\n',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.normal,
                                                  color: theme.canvasColor
                                                      .withOpacity(0.7),
                                                ),
                                              ),
                                              Text(
                                                '• Aadhaar Card\n'
                                                '• PAN Card\n'
                                                '• Bank Passbook/Cheque\n',
                                                textAlign: TextAlign.left,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: theme.primaryColor,
                                                ),
                                              ),
                                              Text(
                                                'Ensure all images are clear and readable before continuing.',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: theme.canvasColor
                                                      .withOpacity(0.6),
                                                ),
                                              ),
                                            ],
                                          ),
                                          actions: [
                                            CupertinoDialogAction(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: Text(
                                                'Cancel',
                                                style: TextStyle(
                                                    color: theme.canvasColor
                                                        .withOpacity(0.7)),
                                              ),
                                            ),
                                            CupertinoDialogAction(
                                              isDefaultAction: true,
                                              onPressed: () {
                                                Navigator.pop(context);
                                                Navigator.pushReplacement(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        RegisterPage(),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                'Continue',
                                                style: TextStyle(
                                                  color: theme.primaryColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: "New user? ",
                                            style: TextStyle(
                                              color: theme.canvasColor,
                                              fontWeight: FontWeight.normal,
                                              fontSize: 14,
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'Register',
                                            style: TextStyle(
                                              color: theme.primaryColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 60,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Dropdown styled like CustomTextField

  // OTP send/verify logic
  void _handleLoginOrOtp() async {
    if (!_formKey.currentState!.validate() || _mobileController.text.isEmpty)
      return;
    setState(() => isLoading = true);

    final mobile = _mobileController.text.trim();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    try {
      if (!otpSent) {
        final result = await userProvider.sendOTP(mobile);

        final bool success = result?['success'] == true;
        final String message = result?['message'] ?? 'Something went wrong';

        if (success) {
          CustomToast.show(
            context,
            'OTP sent to  $mobile',
            isSuccess: true,
          );
          setState(() {
            otpSent = true;
            _readOnly = true;
          });
        } else {
          CustomToast.show(
            context,
            'Failure: $message',
            isSuccess: false,
          );
        }
      } else {
        final otp = _otpController.text.trim();

        if (otp.length != 6) {
          CustomToast.show(context, 'Invalid OTP', isSuccess: false);
          return;
        }

        final result = await userProvider.verifyOTP(mobile, otp);

        final bool success = result['success'] == true;
        final String message = result['message'] ?? 'Something went wrong';

        if (success) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', true);
          //print(result['message']);
          setState(() {
            _initializePromoterLevel();
          });
          CustomToast.show(context, 'Login Successful!', isSuccess: true);
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.navigation,
          );
        } else {
          CustomToast.show(context, 'Failure: $message', isSuccess: false);
        }
      }
    } catch (e, stackTrace) {
      debugPrintStack(label: 'OTP Error', stackTrace: stackTrace);
      CustomToast.show(
        context,
        'An error occurred: ${e.toString()}',
        isSuccess: false,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _sendOtpAndOpenScreen(String mobile) async {
    if (isLoading || otpSent) return;
    setState(() => isLoading = true);

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    try {
      final result = await userProvider.sendOTP(mobile);
      final bool success = result?['success'] == true;
      final String message = result?['message'] ?? 'Something went wrong';

      if (success) {
        CustomToast.show(
          context,
          'OTP sent to  $mobile',
          isSuccess: true,
        );
        setState(() {
          otpSent = true;
          _readOnly = true;
        });
      } else {
        CustomToast.show(
          context,
          'Failure: $message',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}
