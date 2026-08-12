import 'dart:convert';
import 'dart:developer';
import 'dart:io' as io;
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/constant/app_constant.dart';
import 'package:promoter_ott/app/core/network/document_upload_service.dart';
import 'package:promoter_ott/app/core/utils/title_case_text_formatter.dart';
import 'package:promoter_ott/app/widgets/show_toast.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/response/currentPromoterResponse.dart';
import 'package:promoter_ott/data/models/response/errorResponse.dart';
import 'package:promoter_ott/data/models/response/getUserResponse.dart';
import 'package:universal_html/html.dart' as html;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/prefrense_constant.dart';
import 'package:promoter_ott/data/models/response/updateUserResponse.dart';
import '../../data/models/request/user_request.dart';
import '../../data/models/response/addUserResponse.dart';
import '../../data/models/entity/user.dart';
import '../core/constant/api_constant.dart';
import '../core/network/api_helper.dart';
import '../core/storage/storage_service.dart';
import '../core/storage/persistence_sanitizer.dart';
import '../core/utils/sharepreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  bool _isUpdatingProfile = false;
  bool get isUpdatingProfile => _isUpdatingProfile;
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController countryController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController districtController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController officeBuildingController = TextEditingController();
  TextEditingController registrationDateController = TextEditingController();
  TextEditingController profileController = TextEditingController();
  TextEditingController pinCodeDateController = TextEditingController();
  TextEditingController refferedByController = TextEditingController();
  TextEditingController refferalCodeController = TextEditingController();
  TextEditingController roleController = TextEditingController();
  String? selectedGender;
  List<String> selectedLanguages = [];

  TextEditingController newFirstNameController = TextEditingController();
  TextEditingController newLastNameController = TextEditingController();
  TextEditingController newEmailController = TextEditingController();
  TextEditingController newMobileController = TextEditingController();
  TextEditingController newTalukaController = TextEditingController();
  TextEditingController newCountryController = TextEditingController();
  TextEditingController newStateController = TextEditingController();
  TextEditingController newDistrictController = TextEditingController();
  TextEditingController newDobController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController newConfirmPasswordController = TextEditingController();
  TextEditingController newProfileController = TextEditingController();
  String? newSelectedGender;
  List<String> newSelectedLanguages = [];

  bool isEnbale = false;

  UserProvider() {
    loadUserFromStorage();
  }

  Future<void> loadUserFromStorage() async {
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    if (user != null) {
      userObject = user;
      loadProfileControllersFromUser(user);
      final storedPromoter =
          await LocalSharePreferences.localSharePreferences.getPromoter();
      if (storedPromoter != null) {
        _promoter = storedPromoter;
      }
      notifyListeners();
    }
  }

  setValue() async {
    await loadUserFromStorage();
  }

  checkValidation() {
    if (firstNameController.text.isNotEmpty &&
        lastNameController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        mobileController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty &&
        dobController.text.isNotEmpty) {
      isEnbale = true;
    } else {
      isEnbale = false;
    }
    notifyListeners();
  }

  // List<User> _users = [];
  // List<User> _filteredUsers = [];

  // List<User> get users => _users;
  // List<User> get filteredUsers => _filteredUsers;
  //User user = User();

  User userObject = User();
  User get userObj => userObject;

  User _newUser = User(); // used for creation
  User get newUser => _newUser;

  // Create a new user
  Future<Map<String, dynamic>> createUser() async {
    //log("=Nation=${userObject.location!.country}=State=${userObject.location!.state}=District=${userObject.location!.district}=Taluka=${userObject.location!.taluka}=Area=${userObject.location!.area}=City=${userObject.location!.city}");
    String apiUrl = ApiConstant.registration;
    //UserRequest userRequest = UserRequest();'
    PromoterObject? promoterLevel =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    RegisterUser registerUser = RegisterUser(
      firtsName: newFirstNameController.text,
      lastName: newLastNameController.text,
      mobileNumber: newMobileController.text,
      refferedBy: userObject.refferCode!,
      emailId: newEmailController.text,
      dob: newDobController.text,
    );

    ApiHelper apiHelper = ApiHelper();
    log('create user = ${registerUser.toJson()}');
    try {
      var response =
          await apiHelper.postApiWithBody(apiUrl, registerUser.toJson());
      //log('====createUser status==== ${response.statusCode}');
      //log('====createUser refferal code ==== ${userObject.refferCode!}');

      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        //log('====createUser body==== ${responseBody.toString()}');

        GetUserResponse addUserResponse =
            GetUserResponse.fromJson(responseBody);
        if (addUserResponse.success == true) {
          if (addUserResponse.data != null) {
            _newUser = addUserResponse.data!.user!;

            newFirstNameController.clear();
            newLastNameController.clear();
            newEmailController.clear();
            newMobileController.clear();
            newPasswordController.clear();
            newConfirmPasswordController.clear();
            newDobController.clear();
            newCountryController.clear();
            newStateController.clear();
            newDistrictController.clear();
            newTalukaController.clear();
            newProfileController.clear();

            notifyListeners();

            return {'success': true, 'message': 'User created successfully'};
          } else {
            debugPrint("Empty data: ${addUserResponse.message}");
            return {
              'success': false,
              'message': addUserResponse.message ?? 'No data returned'
            };
          }
        } else {
          debugPrint("Error: ${addUserResponse.message}");
          return {
            'success': false,
            'message': addUserResponse.message ?? 'Error in response'
          };
        }
      } else if (response.statusCode == 500) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        ErrorResposne addUserResponse = ErrorResposne.fromJson(responseBody);
        return {'success': false, 'message': addUserResponse.message};
        // throw Exception('Failed to add user. Status code: ${response.statusCode}');
      } else {
        return {'success': false, 'message': 'Something went wrong!'};
      }
    } catch (error) {
      debugPrint("Error: $error");
      return {
        'success': false,
        'message': 'An error occurred while adding user: $error'
      };
    }
  }

  // Update user data
  Future<Map<String, Object>> updateUser() async {
    if (_isUpdatingProfile) {
      return {
        'success': false,
        'message': 'Profile update is already in progress.'
      };
    }
    if (validateProfileUpdate().isNotEmpty) {
      return {
        'success': false,
        'message': 'Please complete all required fields.'
      };
    }
    _isUpdatingProfile = true;
    notifyListeners();
    try {
      User? user = await LocalSharePreferences.localSharePreferences.getUser();
      if (user?.id == null) {
        return {'success': false, 'message': 'User details are unavailable.'};
      }
      String apiUrl = ApiConstant.editUserById;
      ApiHelper apiHelper = ApiHelper();
      final data = buildProfileUpdatePayload(user!.id!);
      log("Updating user with data : == : $data");

      var response = await apiHelper.putApiWithBody(apiUrl, data);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        UpdateUserResponse updateUserResponse =
            UpdateUserResponse.fromJson(responseBody);

        log("data: ${updateUserResponse.message}");
        if (updateUserResponse.success == true) {
          if (updateUserResponse.data != null) {
            userObject = updateUserResponse.data!.user!;
            // user = updateUserResponse.data!;
            log("before SEtData ${user.firstName}");
            LocalSharePreferences localSharePreferences =
                LocalSharePreferences();
            localSharePreferences.setString(
                SharedPreferencesConstant.currentUser,
                jsonEncode(updateUserResponse.data!.user));
            notifyListeners();
            return {
              'success': true,
              'message': updateUserResponse.message ?? ""
            };
          } else {
            log("Empty data: ${updateUserResponse.message}");
            return {
              'success': false,
              'message': updateUserResponse.message ?? 'No data returned'
            };
          }
        } else {
          log("Error: ${updateUserResponse.message}");
          return {
            'success': false,
            'message': updateUserResponse.message ?? 'Error in response'
          };
        }
      } else if (response.statusCode == 401 || response.statusCode == 500) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        AddUserResponse addUserResponse =
            AddUserResponse.fromJson(responseBody);
        log("Error: ${addUserResponse.message}");
        return {
          'success': false,
          'message': addUserResponse.message ?? 'Error in response'
        };
      } else {
        return {'failure': true, 'message': 'Something went wrong!'};
        // throw Exception('Failed to add user. Status code: ${response.statusCode}');
      }
    } catch (error) {
      log("Error: $error");
      return {
        'success': false,
        'message': 'An error occurred while update user: $error'
      };
    } finally {
      _isUpdatingProfile = false;
      notifyListeners();
    }
  }

  Map<String, String> validateProfileUpdate() {
    final errors = <String, String>{};
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final email = emailController.text.trim();
    final mobile = mobileController.text.trim();
    if (firstName.isEmpty) errors['firstName'] = 'First name is required';
    if (lastName.isEmpty) errors['lastName'] = 'Last name is required';
    if (email.isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      errors['email'] = 'Invalid email address';
    }
    if (mobile.isEmpty) {
      errors['mobile'] = 'Phone number is required';
    } else if (!RegExp(r'^\d{10}$').hasMatch(mobile)) {
      errors['mobile'] = 'Enter a valid 10-digit mobile number';
    }
    return errors;
  }

  Map<String, dynamic> buildProfileUpdatePayload(int userId) => {
        "emailId": emailController.text.trim(),
        "firstName": titleCaseText(firstNameController.text.trim()),
        "id": userId,
        "lastName": titleCaseText(lastNameController.text.trim()),
        "mobileNumber": mobileController.text.trim(),
        "profilePhoto": profileController.text.trim(),
        "country": countryController.text.trim(),
        "state": stateController.text.trim(),
        "district": districtController.text.trim(),
        "taluka": newTalukaController.text.trim(),
        "city": cityController.text.trim(),
        "location": {
          "country": countryController.text.trim(),
          "state": stateController.text.trim(),
          "district": districtController.text.trim(),
          "taluka": newTalukaController.text.trim(),
          "city": cityController.text.trim(),
        }
      };

  void loadProfileControllersFromUser(User user) {
    if (user.firstName != null) firstNameController.text = user.firstName!;
    if (user.lastName != null) lastNameController.text = user.lastName!;
    if (user.emailId != null) emailController.text = user.emailId!;
    if (user.mobileNumber != null) mobileController.text = user.mobileNumber!;
    if (user.profilePhoto != null) profileController.text = user.profilePhoto!;
    if (user.dob != null) dobController.text = user.dob!;
    if (user.location != null) {
      if (user.location!.country != null)
        countryController.text = user.location!.country!;
      if (user.location!.state != null)
        stateController.text = user.location!.state!;
      if (user.location!.district != null)
        districtController.text = user.location!.district!;
      if (user.location!.taluka != null)
        newTalukaController.text = user.location!.taluka!;
      if (user.location!.city != null)
        cityController.text = user.location!.city!;
    }
  }

  // Delete a user
  Future<void> deleteUser(int id) async {
    String apiUrl = ApiConstant.deleteUserById(id);
    ApiHelper apiHelper = ApiHelper();
    try {
      var response = await apiHelper.deleteApi(apiUrl);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        AddUserResponse deleteUserResponse =
            AddUserResponse.fromJson(responseBody);
        if (deleteUserResponse.success == true) {
          notifyListeners();
        } else {
          debugPrint("Error: ${deleteUserResponse.message}");
        }
      } else {
        throw Exception(
            'Failed to delete user. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while delete user.');
    }
  }

  Future<void> getUserById(int id) async {
    String apiUrl = ApiConstant.getUserById(id);
    ApiHelper apiHelper = ApiHelper();
    try {
      var response = await apiHelper.getApi(apiUrl);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        GetUserResponse addUserResponse =
            GetUserResponse.fromJson(responseBody);
        if (addUserResponse.success == true) {
          if (addUserResponse.data != null &&
              addUserResponse.data!.user != null) {
            userObject = addUserResponse.data!.user!;
            LocalSharePreferences localSharePreferences =
                LocalSharePreferences();
            await localSharePreferences.setString(
                SharedPreferencesConstant.currentUser, jsonEncode(userObject));
            loadProfileControllersFromUser(userObject);
            await fetchPromoterByUserId(id);
            notifyListeners();
          } else {
            debugPrint("empty data: ${addUserResponse.message}");
          }
        } else {
          debugPrint("Error: ${addUserResponse.message}");
        }
      } else {
        throw Exception(
            'Failed to fetch user. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
    }
  }

  setDate(DateTime pickedDate, bool isDob) {
    if (isDob) {
      dobController.text = pickedDate.toLocal().toString().split(' ')[0];
    } else {
      registrationDateController.text =
          pickedDate.toLocal().toString().split(' ')[0];
    }

    notifyListeners();
  }

//Login - send otp
  sendOTP(String mobile) async {
    String apiUrl = ApiConstant.sendOTP(mobile);

    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.postApi(apiUrl);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        GetUserResponse addUserResponse =
            GetUserResponse.fromJson(responseBody);

        //log("= data: ${addUserResponse.message}");

        if (addUserResponse.success == true) {
          //log('= $addUserResponse');
          return {'success': true, 'message': 'OTP sent'};
        } else {
          return {
            'success': false,
            'message': 'User not found',
          };
        }
      } else if (response.statusCode == 401 ||
          response.statusCode == 500 ||
          response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Error in response',
        };
      } else {
        return {
          'failure': true,
          'message': 'Something went wrong!',
        };
        // throw Exception('Failed to add user. Status code: ${response.statusCode}');
      }
    } on io.SocketException {
      return {
        'success': false,
        'message':
            'No internet connection. Please check your network and try again.',
      };
    } catch (error) {
      log("Error: $error");
      return {'success': false, 'message': 'error: $error'};
    }
  }

//verify otp
  Future<Map<String, dynamic>> verifyOTP(String mobile, String otp) async {
    final apiUrl = ApiConstant.verifyOTP(mobile, otp);
    final apiHelper = ApiHelper();

    try {
      final response = await apiHelper.postApi(apiUrl);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);
        final getUserResponse = GetUserResponse.fromJson(responseBody);

        final user = getUserResponse.data?.user;

        if (getUserResponse.success == true && user != null) {
          if (user.active == true) {
            final hasPromoterRole = user.role?.any(
                  (role) => role.toLowerCase() == "promoter",
                ) ??
                false;

            if (hasPromoterRole) {
              userObject = user;

              final localPrefs = LocalSharePreferences();
              await localPrefs.setBool(SharedPreferencesConstant.isLogin, true);
              await localPrefs.setString(
                SharedPreferencesConstant.currentUser,
                jsonEncode(user),
              );

              await fetchPromoterByUserId(user.id!);
              notifyListeners();

              return {
                'success': true,
                'message': 'User logged in successfully',
              };
            } else {
              return {
                'success': false,
                'message':
                    'You are not promoter..try with promoter credentials...',
              };
            }
          } else {
            return {
              'success': false,
              'message': 'Your account is inactive or may have been deleted.',
            };
          }
        } else {
          return {
            'success': false,
            'message': getUserResponse.message ?? 'Invalid response data.',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Authentication failed. Try again later.',
        };
      }
    } on io.SocketException {
      return {
        'success': false,
        'message': 'No internet connection. Please check your network.',
      };
    } catch (error, stackTrace) {
      debugPrint('OTP Verification Error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return {
        'success': false,
        'message': 'An error occurred while verifying OTP: $error',
      };
    }
  }

//login
  login(String username, String password) async {
    return twoStepLogin(username, password);
  }

  Future<Map<String, dynamic>> twoStepLogin(
      String username, String password) async {
    final apiHelper = ApiHelper();
    final data = {"username": username, "password": password};

    try {
      final response = await apiHelper.postApiWithoutBodyAndToken(
        ApiConstant.login,
        data,
      );
      final responseBody = _decodeMap(response.body);
      final responseData = responseBody['data'] is Map<String, dynamic>
          ? responseBody['data'] as Map<String, dynamic>
          : <String, dynamic>{};
      final success = response.statusCode == 200 &&
          (responseBody['success'] == true || responseData.isNotEmpty);

      if (success) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          SharedPreferencesConstant.pendingLoginUsername,
          (responseData['username'] ?? username).toString(),
        );
        await prefs.setString(
          SharedPreferencesConstant.pendingLoginMobileNumber,
          (responseData['mobileNumber'] ?? username).toString(),
        );
        final userId = _asInt(responseData['userId']);
        if (userId != null) {
          await prefs.setInt(
            SharedPreferencesConstant.pendingLoginUserId,
            userId,
          );
        }
        notifyListeners();

        return {
          'success': true,
          'message': responseBody['message'] ??
              'Username and password verified. OTP sent successfully.',
          'data': responseData,
        };
      }

      return {'success': false, 'message': _messageFromBody(responseBody)};
    } on io.SocketException {
      return {
        'success': false,
        'message':
            'No internet connection. Please check your network and try again.'
      };
    } catch (error) {
      debugPrint("Error: $error");
      return {
        'success': false,
        'message': 'An error occurred while logging user: $error'
      };
    }
  }

  Future<Map<String, dynamic>> verifyTwoStepOtp({
    required String username,
    required String otp,
  }) async {
    final apiHelper = ApiHelper();

    try {
      final deviceInfo = await _collectDeviceInfo();
      final requestData = {
        ...deviceInfo,
        "deviceType":
            deviceInfo["osName"]?.toLowerCase() == "web" ? "WEB" : "MOBILE",
        "otp": otp,
        "username": username,
      };
      final response = await apiHelper.postApiWithoutBodyAndToken(
        ApiConstant.verifyTwoStepOtp,
        requestData,
      );
      final responseBody = _decodeMap(response.body);
      final responseData = responseBody['data'] is Map<String, dynamic>
          ? responseBody['data'] as Map<String, dynamic>
          : <String, dynamic>{};
      final token = responseData['token']?.toString() ?? '';
      final sessionId = responseData['sessionId']?.toString() ?? '';

      if (response.statusCode == 200 && token.isNotEmpty) {
        final userMap = responseData['user'] is Map<String, dynamic>
            ? responseData['user'] as Map<String, dynamic>
            : <String, dynamic>{};
        final user = User.fromJson(userMap);
        final prefs = await SharedPreferences.getInstance();
        final pendingUserId =
            prefs.getInt(SharedPreferencesConstant.pendingLoginUserId);
        final userId = user.id ?? pendingUserId;

        if (user.active == false) {
          return {
            'success': false,
            'message': 'Your account is inactive or may have been deleted.',
          };
        }

        final hasPromoterRole = user.role?.any(
              (role) => role.toString().toLowerCase() == "promoter",
            ) ??
            false;
        if (user.role != null && user.role!.isNotEmpty && !hasPromoterRole) {
          return {
            'success': false,
            'message': 'You are not promoter..try with promoter credentials...',
          };
        }

        userObject = user;
        final refreshToken = responseData['refreshToken']?.toString();
        await StorageService.instance.auth.setSession(
          accessToken: token,
          refreshToken: refreshToken,
          sessionId: sessionId,
        );

        // Old APIs occasionally include credential fields in the user object.
        // They are never persisted by the new write path.
        final persistedUser = PersistenceSanitizer.userRecord(userMap);
        final safeEncodedUser = jsonEncode(persistedUser);

        await Future.wait([
          prefs.setString(
            SharedPreferencesConstant.currentUser,
            safeEncodedUser,
          ),
          prefs.setBool(SharedPreferencesConstant.isLogin, true),
          prefs.setBool('isLoggedIn', true),
        ]);

        if (userId != null && userId > 0) {
          await fetchPromoterByUserId(userId);
        }
        notifyListeners();

        return {
          'success': true,
          'message': responseBody['message'] ?? 'Login Successful!',
        };
      }

      return {'success': false, 'message': _messageFromBody(responseBody)};
    } on io.SocketException {
      return {
        'success': false,
        'message': 'No internet connection. Please check your network.',
      };
    } catch (error, stackTrace) {
      debugPrint('Two-step OTP Verification Error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return {
        'success': false,
        'message': 'An error occurred while verifying OTP: $error',
      };
    }
  }

  Map<String, dynamic> _decodeMap(String body) {
    try {
      final decoded = json.decode(body);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String _messageFromBody(Map<String, dynamic> body) {
    final message = body['message'] ?? body['error'] ?? body['detail'];
    return message?.toString().isNotEmpty == true
        ? message.toString()
        : 'Something went wrong!';
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Future<Map<String, String>> _collectDeviceInfo() async {
    final prefs = await SharedPreferences.getInstance();
    var deviceId = prefs.getString('deviceId');
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = DateTime.now().microsecondsSinceEpoch.toString();
      await prefs.setString('deviceId', deviceId);
    }

    if (kIsWeb) {
      final userAgent = html.window.navigator.userAgent;
      return {
        "appVersion": AppConstant.appVersion,
        "deviceId": deviceId,
        "deviceMetadata": userAgent,
        "deviceName": html.window.navigator.platform ?? "Web",
        "deviceToken": prefs.getString('deviceToken') ?? "",
        "osName": "Web",
      };
    }

    final osName = io.Platform.operatingSystem;
    String deviceName = osName;
    try {
      deviceName = io.Platform.localHostname;
    } catch (_) {}

    return {
      "appVersion": AppConstant.appVersion,
      "deviceId": deviceId,
      "deviceMetadata":
          '${io.Platform.operatingSystem} ${io.Platform.operatingSystemVersion}',
      "deviceName": deviceName,
      "deviceToken": prefs.getString('deviceToken') ?? "",
      "osName": osName,
    };
  }

  PromoterObject _promoter = PromoterObject();
  PromoterObject get promoter => _promoter;

  //fetch promoter
  Future<void> fetchPromoterByUserId(int userId) async {
    String apiUrl = ApiConstant.getPromoterByUserId(userId);
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.getApi(apiUrl);
      debugPrint("promoter by id response::: ${response.body}");

      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        PromoterResponse promoterResponse =
            PromoterResponse.fromJson(responseBody);
        if (promoterResponse.success == true) {
          if (promoterResponse.data != null &&
              promoterResponse.data!.cast != null) {
            _promoter = promoterResponse.data!.cast!;
            LocalSharePreferences localSharePreferences =
                LocalSharePreferences();
            await localSharePreferences.setString(
                SharedPreferencesConstant.currentPromoter,
                jsonEncode(_promoter));
            notifyListeners();
          } else {
            debugPrint("No promoter data found: ${promoterResponse.message}");
          }
        } else {
          debugPrint("Promoter fetch response un-successful: ${promoterResponse.message}");
        }
      } else {
        debugPrint(
            'Failed to fetch Promoter. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error fetching promoter by user ID: $error");
    }
  }

  io.File? _imageFile; // Mobile/Desktop
  html.File? _webFile; // Web
  String? _uploadedImageUrl;
  bool _isUploading = false;

  io.File? get imageFile => _imageFile;
  html.File? get webFile => _webFile;
  String? get uploadedImageUrl => _uploadedImageUrl;
  bool get isUploading => _isUploading;

  // Pick Image
  Future<void> pickImage() async {
    try {
      if (kIsWeb) {
        final uploadInput = html.FileUploadInputElement();
        uploadInput.accept = 'image/*';
        uploadInput.click();

        uploadInput.onChange.listen((event) async {
          if (uploadInput.files != null && uploadInput.files!.isNotEmpty) {
            _webFile = uploadInput.files!.first;
            notifyListeners();
            await uploadImage();
          }
        });
      } else {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: ImageSource.gallery);

        if (pickedFile != null) {
          _imageFile = io.File(pickedFile.path);
          notifyListeners();
          await uploadImage();
        }
      }
    } catch (e) {
      log('Error picking image: $e');
    }
  }

  // Upload Image
  Future<void> uploadImage() async {
    _isUploading = true;
    notifyListeners();

    try {
      String? fileUrl;
      if (kIsWeb && _webFile != null) {
        final reader = html.FileReader();
        reader.readAsArrayBuffer(_webFile!);
        await reader.onLoad.first;

        final result = reader.result;
        final bytes = result is ByteBuffer
            ? Uint8List.view(result)
            : result is List<int>
                ? result
                : <int>[];
        fileUrl = await DocumentUploadService.uploadDocumentBytes(
          bytes: bytes,
          fileName: _webFile!.name,
        );
      } else if (_imageFile != null) {
        fileUrl = await uploadDocument(_imageFile!);
      }

      if (fileUrl != null && fileUrl.isNotEmpty) {
        _uploadedImageUrl = fileUrl;
        profileController.text = _uploadedImageUrl!;
        log('Image uploaded: $_uploadedImageUrl');
      } else {
        log(DocumentUploadService.lastError ?? 'Upload failed');
      }
    } catch (e) {
      log('Error uploading image: $e');
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  void clear() {
    _imageFile = null;
    _webFile = null;
    _uploadedImageUrl = null;
    notifyListeners();
  }
}

class RegisterUser {
  final String firtsName; // consider renaming to firstName
  final String lastName;
  final String mobileNumber;
  final String refferedBy;
  final String emailId;
  final String dob;

  RegisterUser({
    required this.firtsName,
    required this.lastName,
    required this.mobileNumber,
    required this.refferedBy,
    required this.emailId,
    required this.dob,
  });

  // toJson for API body
  Map<String, dynamic> toJson() {
    return {
      'firtsName': firtsName,
      'lastName': lastName,
      'mobileNumber': mobileNumber,
      'refferedBy': refferedBy,
      'emailId': emailId,
      'dob': dob,
    };
  }

  factory RegisterUser.fromJson(Map<String, dynamic> json) {
    return RegisterUser(
      firtsName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      refferedBy: json['refferedBy'] ?? '',
      emailId: json['emailId'] ?? '',
      dob: json['dob'] ?? '',
    );
  }
}
