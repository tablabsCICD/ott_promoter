import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/document_upload_service.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/services/location_service.dart';
import 'package:promoter_ott/app/core/utils/ifsc_code.dart';

class RegistrationValidationResult {
  const RegistrationValidationResult(this.errors);

  final Map<String, String> errors;
  bool get isValid => errors.isEmpty;
  int? get firstInvalidStep => isValid
      ? null
      : RegisterProvider.registrationFieldSteps[errors.keys.first];
  String? get firstInvalidField => isValid ? null : errors.keys.first;
}

class RegisterProvider extends ChangeNotifier {
  static const Map<String, int> registrationFieldSteps = {
    'firstName': 0,
    'lastName': 0,
    'level': 0,
    'mobileNumber': 0,
    'mobileNumber2': 0,
    'email': 0,
    'password': 0,
    'confirmPassword': 0,
    'dob': 0,
    'gender': 0,
    'maritalStatus': 0,
    'state': 1,
    'district': 1,
    'taluka': 1,
    'city': 1,
    'pincode': 1,
    'education': 1,
    'workExperience': 1,
    'livePhoto': 2,
    'bankProof': 2,
    'aadharCard': 2,
    'panCard': 2,
    'bankHolder': 3,
    'bankName': 3,
    'bankAccount': 3,
    'bankIfsc': 3,
  };
  final ImagePicker _picker = ImagePicker();

  RegisterProvider() {
    firstNameController.addListener(_onNameChanged);
    lastNameController.addListener(_onNameChanged);
    initializeIndiaLocations();
  }

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController mobileNumber2Controller = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController educationController = TextEditingController();
  final TextEditingController workExperienceController =
      TextEditingController();
  final TextEditingController referredByController = TextEditingController();

  final TextEditingController cityController = TextEditingController();
  final TextEditingController talukaController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController manualStateController = TextEditingController();
  final TextEditingController manualDistrictController =
      TextEditingController();

  final TextEditingController bankHolderController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController bankAccountController = TextEditingController();
  final TextEditingController bankIfscController = TextEditingController();

  String selectedLevel = 'Taluka';
  String selectedGender = 'Male';
  String selectedMaritalStatus = 'Unmarried';

  static const String selectedCountry = 'India';
  String selectedState = '';
  String selectedDistrict = '';
  bool isManualState = false;
  bool isManualDistrict = false;
  bool isLoadingLocations = false;
  bool _locationsLoaded = false;
  List<String> indiaStates = <String>[];
  List<String> indiaDistricts = <String>[];
  final Map<String, List<String>> _districtByState = {};

  File? livePhoto;
  File? aadharCard;
  File? panCard;
  File? identityProof;
  File? addressProof;
  File? bankProof;

  String livePhotoUrl = '';
  String aadharUrl = '';
  String panUrl = '';
  String identityProofUrl = '';
  String addressProofUrl = '';
  String bankProofUrl = '';
  Map<String, List<int>>? _webDocumentBytes;
  Map<String, String>? _webDocumentNames;

  // Lazy initialization also supports provider instances retained by Web hot
  // reload from before these fields existed.
  Map<String, List<int>> get _webBytes =>
      _webDocumentBytes ??= <String, List<int>>{};
  Map<String, String> get _webNames => _webDocumentNames ??= <String, String>{};

  File? _documentFile(String type) {
    switch (type) {
      case 'livePhoto':
        return livePhoto;
      case 'aadharCard':
        return aadharCard;
      case 'panCard':
        return panCard;
      case 'identityProof':
        return identityProof;
      case 'addressProof':
        return addressProof;
      case 'bankProof':
        return bankProof;
      default:
        return null;
    }
  }

  bool hasSelectedDocument(String type) {
    if (_documentFile(type) == null) return false;
    if (!kIsWeb) return true;
    final bytes = _webDocumentBytes?[type];
    final name = _webDocumentNames?[type];
    return bytes != null && bytes.isNotEmpty && name != null && name.isNotEmpty;
  }

  File? selectedDocument(String type) =>
      hasSelectedDocument(type) ? _documentFile(type) : null;

  bool isSubmitting = false;

  String get promoterName =>
      '${firstNameController.text.trim()} ${lastNameController.text.trim()}'
          .trim();
  String get finalState =>
      isManualState ? manualStateController.text.trim() : selectedState;
  String get finalDistrict => isManualDistrict
      ? manualDistrictController.text.trim()
      : selectedDistrict;

  void _onNameChanged() {
    notifyListeners();
  }

  void setLevel(String value) {
    selectedLevel = value;
    notifyListeners();
  }

  void setGender(String value) {
    selectedGender = value;
    notifyListeners();
  }

  void setMaritalStatus(String value) {
    selectedMaritalStatus = value;
    notifyListeners();
  }

  void setStateValue(String value) {
    isManualState = false;
    manualStateController.clear();
    selectedState = value.toLowerCase() == 'maharaja' ? 'Maharashtra' : value;
    indiaDistricts = List<String>.from(_districtByState[selectedState] ?? []);
    selectedDistrict = '';
    isManualDistrict = false;
    manualDistrictController.clear();
    notifyListeners();
  }

  void setDistrict(String value) {
    isManualDistrict = false;
    manualDistrictController.clear();
    selectedDistrict = value;
    notifyListeners();
  }

  void enableManualState() {
    isManualState = true;
    selectedState = '';
    indiaDistricts = <String>[];
    selectedDistrict = '';
    isManualDistrict = true;
    manualDistrictController.clear();
    notifyListeners();
  }

  void enableManualDistrict() {
    isManualDistrict = true;
    selectedDistrict = '';
    notifyListeners();
  }

  void disableManualDistrict() {
    isManualDistrict = false;
    manualDistrictController.clear();
    notifyListeners();
  }

  Future<void> initializeIndiaLocations() async {
    if (_locationsLoaded || isLoadingLocations) return;
    isLoadingLocations = true;
    notifyListeners();

    try {
      final states = await LocationService.instance.getStates('India');
      final Map<String, List<String>> localDistrictByState = {};
      for (final state in states) {
        final dists = await LocationService.instance.getDistricts('India', state);
        localDistrictByState[state] = dists;
      }

      indiaStates = states;
      _districtByState
        ..clear()
        ..addAll(localDistrictByState);
      _locationsLoaded = true;
    } catch (_) {
      _locationsLoaded = true;
    } finally {
      isLoadingLocations = false;
      notifyListeners();
    }
  }

  Future<void> pickLivePhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
    );

    if (image != null) {
      if (kIsWeb) {
        _webBytes['livePhoto'] = await image.readAsBytes();
        _webNames['livePhoto'] = image.name;
      }
      livePhoto = File(image.path);
      notifyListeners();

      try {
        livePhotoUrl = await _uploadFile('livePhoto', livePhoto);
      } catch (e) {
        debugPrint('Immediate upload failed for livePhoto: $e');
        // Let it retry on final submit if it failed here
      }
    }
  }

  Future<void> pickDocument(String type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: kIsWeb,
    );

    if (result == null || result.files.isEmpty) return;

    final selected = result.files.single;
    if (kIsWeb) {
      final bytes = selected.bytes;
      if (bytes == null || bytes.isEmpty) return;
      _webBytes[type] = bytes;
      _webNames[type] = selected.name;
    } else if (selected.path == null || selected.path!.isEmpty) {
      return;
    }

    // A File is retained as the existing selected/not-selected field state.
    // Its filesystem methods are never invoked on Web.
    final file = File(selected.path ?? selected.name);

    switch (type) {
      case 'aadharCard':
        aadharCard = file;
        break;
      case 'panCard':
        panCard = file;
        break;

      case 'identityProof':
        identityProof = file;
        break;
      case 'addressProof':
        addressProof = file;
        break;
      case 'bankProof':
        bankProof = file;
        break;
    }

    notifyListeners();

    try {
      final url = await _uploadFile(type, file);
      switch (type) {
        case 'aadharCard':
          aadharUrl = url;
          break;
        case 'panCard':
          panUrl = url;
          break;
        case 'identityProof':
          identityProofUrl = url;
          break;
        case 'addressProof':
          addressProofUrl = url;
          break;
        case 'bankProof':
          bankProofUrl = url;
          break;
      }
    } catch (e) {
      debugPrint('Immediate upload failed for $type: $e');
    }
  }

  void clearDocument(String type) {
    _webBytes.remove(type);
    _webNames.remove(type);
    switch (type) {
      case 'livePhoto':
        livePhoto = null;
        livePhotoUrl = '';
        break;
      case 'aadharCard':
        aadharCard = null;
        aadharUrl = '';
        break;
      case 'panCard':
        panCard = null;
        panUrl = '';
        break;

      case 'identityProof':
        identityProof = null;
        identityProofUrl = '';
        break;
      case 'addressProof':
        addressProof = null;
        addressProofUrl = '';
        break;
      case 'bankProof':
        bankProof = null;
        bankProofUrl = '';
        break;
    }

    notifyListeners();
  }

  bool get hasRequiredDocuments =>
      hasSelectedDocument('livePhoto') &&
      hasSelectedDocument('aadharCard') &&
      hasSelectedDocument('panCard') &&
      hasSelectedDocument('bankProof');

  RegistrationValidationResult validateCompleteRegistration() {
    final errors = <String, String>{};
    String value(TextEditingController controller) => controller.text.trim();
    void required(String key, String fieldValue, String message) {
      if (fieldValue.isEmpty) errors[key] = message;
    }

    required('firstName', value(firstNameController), 'First name is required');
    required('lastName', value(lastNameController), 'Last name is required');
    required('level', selectedLevel.trim(), 'Please select a promoter level');

    final mobile = value(mobileNumberController);
    required('mobileNumber', mobile, 'Mobile number is required');
    if (mobile.isNotEmpty && !RegExp(r'^\d{10}$').hasMatch(mobile)) {
      errors['mobileNumber'] = 'Enter a valid 10-digit mobile number';
    }
    final alternateMobile = value(mobileNumber2Controller);
    if (alternateMobile.isNotEmpty &&
        !RegExp(r'^\d{10}$').hasMatch(alternateMobile)) {
      errors['mobileNumber2'] = 'Enter a valid 10-digit mobile number';
    } else if (alternateMobile.isNotEmpty && alternateMobile == mobile) {
      errors['mobileNumber2'] = 'Alternate mobile number must be different';
    }

    final email = value(emailController);
    required('email', email, 'Email is required');
    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      errors['email'] = 'Enter a valid email';
    }

    final password = value(passwordController);
    required('password', password, 'Password is required');
    if (password.isNotEmpty && password.length < 6) {
      errors['password'] = 'Password must be at least 6 characters';
    }
    final confirmPassword = value(confirmPasswordController);
    required('confirmPassword', confirmPassword, 'Confirm password is required');
    if (confirmPassword.isNotEmpty && confirmPassword != password) {
      errors['confirmPassword'] = 'Passwords do not match';
    }

    final dob = value(dobController);
    required('dob', dob, 'Date of birth is required');
    final parsedDob = DateTime.tryParse(dob);
    final today = DateTime.now();
    if (dob.isNotEmpty &&
        (parsedDob == null ||
            parsedDob.isBefore(DateTime(1940)) ||
            parsedDob.isAfter(today))) {
      errors['dob'] = 'Enter a valid date of birth';
    }
    required('gender', selectedGender.trim(), 'Please select a gender');
    required('maritalStatus', selectedMaritalStatus.trim(),
        'Please select a marital status');

    required('state', finalState, 'State is required');
    required('district', finalDistrict, 'District is required');
    required('taluka', value(talukaController), 'Taluka is required');
    required('city', value(cityController), 'City is required');
    final pincode = value(pincodeController);
    required('pincode', pincode, 'Pincode is required');
    if (pincode.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(pincode)) {
      errors['pincode'] = 'Enter a valid 6-digit pincode';
    }
    required('education', value(educationController), 'Education is required');
    required('workExperience', value(workExperienceController),
        'Work experience is required');

    if (!hasSelectedDocument('livePhoto')) {
      errors['livePhoto'] = 'Please upload Live Photo';
    }
    if (!hasSelectedDocument('bankProof')) {
      errors['bankProof'] = 'Please upload Bank Proof';
    }
    if (!hasSelectedDocument('aadharCard')) {
      errors['aadharCard'] = 'Please upload Aadhar Card';
    }
    if (!hasSelectedDocument('panCard')) {
      errors['panCard'] = 'Please upload PAN Card';
    }

    required('bankHolder', value(bankHolderController),
        'Bank holder name is required');
    required('bankName', value(bankNameController), 'Bank name is required');
    required('bankAccount', value(bankAccountController),
        'Account number is required');
    final ifscError = validateRequiredIfscCode(bankIfscController.text);
    if (ifscError != null) errors['bankIfsc'] = ifscError;
    return RegistrationValidationResult(errors);
  }

  int? get firstInvalidRequiredStep =>
      validateCompleteRegistration().firstInvalidStep;

  Future<String> _uploadFile(String type, File? file) async {
    if (file == null) return '';

    final String? fileUrl;
    if (kIsWeb) {
      final bytes = _webBytes[type];
      final fileName = _webNames[type];
      if (bytes == null || bytes.isEmpty || fileName == null) {
        // A browser hot reload can retain the File placeholder but cannot
        // retain its bytes. Required files are caught by validation; stale
        // optional files are safely treated as not selected.
        return '';
      }
      fileUrl = await DocumentUploadService.uploadDocumentBytes(
        bytes: bytes,
        fileName: fileName,
        includeAuth: true,
      );
    } else {
      fileUrl = await uploadDocument(file, includeAuth: true);
    }
    if (fileUrl == null || fileUrl.isEmpty) {
      throw Exception(
        DocumentUploadService.lastError ?? 'File upload failed.',
      );
    }

    return fileUrl;
  }

  Future<Map<String, dynamic>> submitRegistration() async {
    if (isSubmitting) {
      return const {
        'success': false,
        'message': 'Registration is already in progress.',
      };
    }
    final validation = validateCompleteRegistration();
    if (!validation.isValid) {
      debugPrint('Registration blocked by validation: ${validation.errors}');
      return {
        'success': false,
        'message': validation.errors.values.first,
      };
    }
    isSubmitting = true;
    notifyListeners();

    try {
      final registeredMobile = mobileNumberController.text.trim();
      
      String finalLivePhotoUrl = this.livePhotoUrl;
      if (finalLivePhotoUrl.isEmpty && livePhoto != null) {
        finalLivePhotoUrl = await _uploadFile('livePhoto', livePhoto);
        this.livePhotoUrl = finalLivePhotoUrl;
      }

      String finalAadharUrl = this.aadharUrl;
      if (finalAadharUrl.isEmpty && aadharCard != null) {
        finalAadharUrl = await _uploadFile('aadharCard', aadharCard);
        this.aadharUrl = finalAadharUrl;
      }

      String finalPanUrl = this.panUrl;
      if (finalPanUrl.isEmpty && panCard != null) {
        finalPanUrl = await _uploadFile('panCard', panCard);
        this.panUrl = finalPanUrl;
      }

      String finalIdentityProofUrl = this.identityProofUrl;
      if (finalIdentityProofUrl.isEmpty && identityProof != null) {
        finalIdentityProofUrl = await _uploadFile('identityProof', identityProof);
        this.identityProofUrl = finalIdentityProofUrl;
      }

      String finalAddressProofUrl = this.addressProofUrl;
      if (finalAddressProofUrl.isEmpty && addressProof != null) {
        finalAddressProofUrl = await _uploadFile('addressProof', addressProof);
        this.addressProofUrl = finalAddressProofUrl;
      }

      String finalBankProofUrl = this.bankProofUrl;
      if (finalBankProofUrl.isEmpty && bankProof != null) {
        finalBankProofUrl = await _uploadFile('bankProof', bankProof);
        this.bankProofUrl = finalBankProofUrl;
      }

      final payload = {
        'access': 'true',
        'addressProof': finalAddressProofUrl,
        'adharCard': finalAadharUrl,
        'area': "",
        'bankAccountNumber': bankAccountController.text.trim(),
        'bankHolderName': bankHolderController.text.trim(),
        'bankIFSCNumber': normalizeIfscCode(bankIfscController.text),
        'bankName': bankNameController.text.trim(),
        'bankProof': finalBankProofUrl,
        'blankCheck': finalBankProofUrl,
        'city': cityController.text.trim(),
        'country': selectedCountry,
        'createdDate': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'district': finalDistrict,
        'dob': dobController.text.trim(),
        'education': educationController.text.trim(),
        'emailId': emailController.text.trim(),
        'firstName': firstNameController.text.trim(),
        'gender': selectedGender,
        'identityProof': finalIdentityProofUrl,
        'lastName': lastNameController.text.trim(),
        'level': selectedLevel,
        'livePhoto': finalLivePhotoUrl,
        'maritalStatus': selectedMaritalStatus,
        'mobileNumber': mobileNumberController.text.trim(),
        'mobileNumber2': mobileNumber2Controller.text.trim(),
        'panCard': finalPanUrl,
        'password': passwordController.text.trim(),
        'pincode': pincodeController.text.trim(),
        'promoterId': 0,
        'promoterName': promoterName,
        'refferedBy': referredByController.text.trim(),
        'role': 'PROMOTER',
        'state': finalState,
        'taluka': talukaController.text.trim(),
        'workExperience': workExperienceController.text.trim(),
      };

      final registrationStopwatch = Stopwatch()..start();
      debugPrint('''
========== PROMOTER REGISTRATION REQUEST =====
METHOD: POST
API: ${ApiConstant.savePromoterWithUserNew}
AUTHENTICATION: anonymous (no bearer token)
HEADERS: {Content-Type: application/json}
PAYLOAD:
${const JsonEncoder.withIndent('  ').convert(payload)}
=============================================
''');

      final response = await ApiHelper().postApiWithBody(
        ApiConstant.savePromoterWithUserNew,
        payload,
        includeAuth: false,
      );

      registrationStopwatch.stop();
      debugPrint('''
========== PROMOTER REGISTRATION RESPONSE ====
API: ${ApiConstant.savePromoterWithUserNew}
STATUS: ${response.statusCode} ${response.reasonPhrase ?? ''}
HEADERS: ${response.headers}
DURATION: ${registrationStopwatch.elapsedMilliseconds} ms
BODY: ${response.body}
=============================================
''');

      Map<String, dynamic> body = const {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) body = decoded;
      } on FormatException {
        // Preserve the HTTP status and raw response in the returned message.
      }

      final bool httpSuccess =
          response.statusCode >= 200 && response.statusCode < 300;
      final dynamic responseSuccess = body['success'];
      final bool apiRejected = responseSuccess == false ||
          responseSuccess.toString().toLowerCase() == 'false';
      final bool success = httpSuccess && !apiRejected;
      final backendMessage = _backendErrorMessage(body);
      final String message = backendMessage ??
          (success
              ? 'Registration completed successfully.'
              : response.body.trim().isNotEmpty
                  ? response.body.trim()
                  : 'Registration failed with status ${response.statusCode}');

      if (success) {
        clearForm();
      }

      return {
        'success': success,
        'message': message,
        'mobileNumber': registeredMobile,
      };
    } catch (e, stackTrace) {
      debugPrint('Registration exception: $e');
      debugPrintStack(stackTrace: stackTrace);
      return {
        'success': false,
        'message': _cleanExceptionMessage(e),
      };
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  static String _cleanExceptionMessage(Object error) {
    return error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  }

  static String? _backendErrorMessage(Map<String, dynamic> body) {
    final messages = <String>[];

    void collect(dynamic value, {String? field}) {
      if (value == null) return;
      if (value is String || value is num || value is bool) {
        final text = value.toString().trim();
        if (text.isEmpty || text.toLowerCase() == 'false') return;
        messages.add(field == null ? text : '$field: $text');
        return;
      }
      if (value is List) {
        for (final item in value) {
          collect(item, field: field);
        }
        return;
      }
      if (value is Map) {
        for (final entry in value.entries) {
          collect(entry.value, field: entry.key.toString());
        }
      }
    }

    collect(body['message']);
    collect(body['error']);
    collect(body['detail']);
    collect(body['errors']);

    final unique = messages.toSet().toList();
    return unique.isEmpty ? null : unique.join('\n');
  }

  void clearForm() {
    firstNameController.clear();
    lastNameController.clear();
    mobileNumberController.clear();
    mobileNumber2Controller.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    dobController.clear();
    educationController.clear();
    workExperienceController.clear();
    referredByController.clear();

    cityController.clear();
    talukaController.clear();
    pincodeController.clear();

    bankHolderController.clear();
    bankNameController.clear();
    bankAccountController.clear();
    bankIfscController.clear();

    selectedLevel = 'Taluka';
    selectedGender = 'Male';
    selectedMaritalStatus = 'Unmarried';
    selectedState = '';
    selectedDistrict = '';
    isManualState = false;
    isManualDistrict = false;
    manualStateController.clear();
    manualDistrictController.clear();
    indiaDistricts = <String>[];

    livePhoto = null;
    aadharCard = null;
    panCard = null;
    identityProof = null;
    addressProof = null;
    bankProof = null;
    _webBytes.clear();
    _webNames.clear();

    notifyListeners();
  }

  @override
  void dispose() {
    firstNameController.removeListener(_onNameChanged);
    lastNameController.removeListener(_onNameChanged);
    firstNameController.dispose();
    lastNameController.dispose();
    mobileNumberController.dispose();
    mobileNumber2Controller.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    dobController.dispose();
    educationController.dispose();
    workExperienceController.dispose();
    referredByController.dispose();

    cityController.dispose();
    talukaController.dispose();
    pincodeController.dispose();
    manualStateController.dispose();
    manualDistrictController.dispose();

    bankHolderController.dispose();
    bankNameController.dispose();
    bankAccountController.dispose();
    bankIfscController.dispose();
    super.dispose();
  }
}
