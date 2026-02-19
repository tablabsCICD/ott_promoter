import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';

class RegisterProvider extends ChangeNotifier {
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
  final TextEditingController dobController = TextEditingController();
  final TextEditingController educationController = TextEditingController();
  final TextEditingController workExperienceController =
      TextEditingController();
  final TextEditingController referredByController = TextEditingController();

  final TextEditingController cityController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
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
  File? blankCheque;
  File? identityProof;
  File? addressProof;
  File? bankProof;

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
    selectedState = value;
    indiaDistricts = List<String>.from(_districtByState[value] ?? []);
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
      final jsonText = await rootBundle.loadString(
        'packages/country_state_city_picker/lib/assets/country.json',
      );
      final List<dynamic> rawList = jsonDecode(jsonText) as List<dynamic>;
      final Map<String, dynamic>? india = rawList
          .cast<Map<String, dynamic>>()
          .where((item) => (item['name'] ?? '').toString() == 'India')
          .cast<Map<String, dynamic>?>()
          .firstWhere((item) => item != null, orElse: () => null);

      if (india == null) {
        _locationsLoaded = true;
        return;
      }

      final List<dynamic> stateList = (india['state'] as List<dynamic>? ?? []);
      final Map<String, List<String>> localDistrictByState = {};
      final List<String> localStates = [];

      for (final dynamic stateObj in stateList) {
        final Map<String, dynamic> state = stateObj as Map<String, dynamic>;
        final String stateName = (state['name'] ?? '').toString().trim();
        if (stateName.isEmpty) continue;

        final List<dynamic> cityList = (state['city'] as List<dynamic>? ?? []);
        final List<String> districts = cityList
            .map((dynamic cityObj) =>
                (cityObj as Map<String, dynamic>)['name'].toString().trim())
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

        localStates.add(stateName);
        localDistrictByState[stateName] = districts;
      }

      localStates.sort();
      indiaStates = localStates;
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
      livePhoto = File(image.path);
      notifyListeners();
    }
  }

  Future<void> pickDocument(String type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);

    switch (type) {
      case 'aadharCard':
        aadharCard = file;
        break;
      case 'panCard':
        panCard = file;
        break;
      case 'blankCheque':
        blankCheque = file;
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
  }

  void clearDocument(String type) {
    switch (type) {
      case 'livePhoto':
        livePhoto = null;
        break;
      case 'aadharCard':
        aadharCard = null;
        break;
      case 'panCard':
        panCard = null;
        break;
      case 'blankCheque':
        blankCheque = null;
        break;
      case 'identityProof':
        identityProof = null;
        break;
      case 'addressProof':
        addressProof = null;
        break;
      case 'bankProof':
        bankProof = null;
        break;
    }

    notifyListeners();
  }

  bool get hasRequiredDocuments =>
      livePhoto != null &&
      aadharCard != null &&
      panCard != null &&
      blankCheque != null;

  Future<String> _uploadFile(File? file) async {
    if (file == null) return '';

    final request =
        http.MultipartRequest('POST', Uri.parse(ApiConstant.uploadImg));
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();

    if (streamedResponse.statusCode != 200) {
      throw Exception(
          'File upload failed with status ${streamedResponse.statusCode}');
    }

    final Map<String, dynamic> decoded = jsonDecode(responseBody);
    final String? fileUrl = decoded['data']?['fileUrl'] as String?;

    if (fileUrl == null || fileUrl.isEmpty) {
      throw Exception('File uploaded but URL was missing from response');
    }

    return fileUrl;
  }

  Future<Map<String, dynamic>> submitRegistration() async {
    isSubmitting = true;
    notifyListeners();

    try {
      final livePhotoUrl = await _uploadFile(livePhoto);
      final aadharUrl = await _uploadFile(aadharCard);
      final panUrl = await _uploadFile(panCard);
      final blankChequeUrl = await _uploadFile(blankCheque);
      final identityProofUrl = await _uploadFile(identityProof);
      final addressProofUrl = await _uploadFile(addressProof);
      final bankProofUrl = await _uploadFile(bankProof);

      final payload = {
        'access': 'true',
        'addressProof': addressProofUrl,
        'adharCard': aadharUrl,
        'area': areaController.text.trim(),
        'bankAccountNumber': bankAccountController.text.trim(),
        'bankHolderName': bankHolderController.text.trim(),
        'bankIFSCNumber': bankIfscController.text.trim(),
        'bankName': bankNameController.text.trim(),
        'bankProof': bankProofUrl,
        'blankCheck': blankChequeUrl,
        'city': cityController.text.trim(),
        'country': selectedCountry,
        'createdDate': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'district': finalDistrict,
        'dob': dobController.text.trim(),
        'education': educationController.text.trim(),
        'emailId': emailController.text.trim(),
        'firstName': firstNameController.text.trim(),
        'gender': selectedGender,
        'identityProof': identityProofUrl,
        'lastName': lastNameController.text.trim(),
        'level': selectedLevel,
        'livePhoto': livePhotoUrl,
        'maritalStatus': selectedMaritalStatus,
        'mobileNumber': mobileNumberController.text.trim(),
        'mobileNumber2': mobileNumber2Controller.text.trim(),
        'panCard': panUrl,
        'pincode': pincodeController.text.trim(),
        'promoterId': 0,
        'promoterName': promoterName,
        'refferedBy': referredByController.text.trim(),
        'role': 'PROMOTER',
        'state': finalState,
        'taluka': talukaController.text.trim(),
        'workExperience': workExperienceController.text.trim(),
      };

      final response = await ApiHelper().postApiWithBody(
        ApiConstant.savePromoterWithUserNew,
        payload,
      );

      final Map<String, dynamic> body = jsonDecode(response.body);
      final String message = (body['message'] ?? 'Request failed').toString();
      final bool success =
          body['success'] == true && response.statusCode == 200;

      if (success) {
        clearForm();
      }

      return {
        'success': success,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Registration failed: $e',
      };
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  void clearForm() {
    firstNameController.clear();
    lastNameController.clear();
    mobileNumberController.clear();
    mobileNumber2Controller.clear();
    emailController.clear();
    dobController.clear();
    educationController.clear();
    workExperienceController.clear();
    referredByController.clear();

    cityController.clear();
    areaController.clear();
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
    blankCheque = null;
    identityProof = null;
    addressProof = null;
    bankProof = null;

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
    dobController.dispose();
    educationController.dispose();
    workExperienceController.dispose();
    referredByController.dispose();

    cityController.dispose();
    areaController.dispose();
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
