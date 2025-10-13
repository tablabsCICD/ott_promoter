import 'dart:convert';
import 'dart:developer';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/widgets/show_toast.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/data/models/response/currentPromoterResponse.dart';
import 'package:promoter_ott/data/models/response/errorResponse.dart';
import 'package:promoter_ott/data/models/response/getUserResponse.dart';
import 'package:universal_html/html.dart' as html;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:promoter_ott/app/core/constant/prefrense_constant.dart';
import 'package:promoter_ott/data/models/response/updateUserResponse.dart';
import '../../data/models/request/user_request.dart';
import '../../data/models/response/addUserResponse.dart';
import '../../data/models/entity/user.dart';
import '../core/constant/api_constant.dart';
import '../core/network/api_helper.dart';
import '../core/utils/sharepreferences.dart';

class UserProvider extends ChangeNotifier {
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

  setValue() async {
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    print("SEtData${user!.firstName}");
    firstNameController.text = user.firstName ?? "";
    lastNameController.text = user.lastName ?? "";
    mobileController.text = user.mobileNumber ?? "";
    emailController.text = user.emailId ?? "";
    dobController.text = user.dob ?? "";
    profileController.text = user.profilePhoto ?? "";
    notifyListeners();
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
    User? user = await LocalSharePreferences.localSharePreferences.getUser();
    String apiUrl = ApiConstant.editUserById;
    ApiHelper apiHelper = ApiHelper();
    Map<String, dynamic> data = {
      "emailId": emailController.text,
      "firstName": firstNameController.text,
      "id": user!.id,
      "lastName": lastNameController.text,
      "mobileNumber": mobileController.text,
      "profilePhoto": profileController.text
    };
    log("Updating user with data : == : $data");

    try {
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
            log("after SEtData ${await localSharePreferences.getString(SharedPreferencesConstant.currentUser)}");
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
            notifyListeners();
          } else {
            debugPrint("empty data: ${addUserResponse.message}");
          }
        } else {
          debugPrint("Error: ${addUserResponse.message}");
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
        log('response===${responseBody}');

        log('getuserresponse ${getUserResponse.data}');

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
  login(String email, String password) async {
    String apiUrl = ApiConstant.login;
    Map<String, dynamic> data = {"emailId": email, "password": password};
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.postApiWithBody(apiUrl, data);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        GetUserResponse addUserResponse =
            GetUserResponse.fromJson(responseBody);

        if (addUserResponse.success == true) {
          if (addUserResponse.data != null) {
            if (addUserResponse.data?.user?.active == true) {
              if (addUserResponse.data?.user?.role?.any((role) =>
                      role.toString().toLowerCase() ==
                      "Promoter".toLowerCase()) ??
                  false) {
                userObject = addUserResponse.data!.user!;
                log(
                  "before SEtData ${userObject.firstName}",
                );
                LocalSharePreferences localSharePreferences =
                    LocalSharePreferences();
                localSharePreferences.setBool(
                    SharedPreferencesConstant.isLogin, true);
                log("check  SEtLogin ${await localSharePreferences.getBool(SharedPreferencesConstant.isLogin)}");
                localSharePreferences.setString(
                    SharedPreferencesConstant.currentUser,
                    jsonEncode(addUserResponse.data!.user));
                log("after SEtData ${await localSharePreferences.getString(SharedPreferencesConstant.currentUser)}");
                await fetchPromoterByUserId(userObject.id!);
                notifyListeners();
                return {
                  'success': true,
                  'message': 'User logged in successfully'
                };
              } else {
                // showToast(
                //     "You are not Promoter..try with promoter credentials...");
                return {
                  'success': false,
                  'message':
                      "You are not promoter..try with promoter credentials..."
                };
              }
            } else {
              return {
                'success': false,
                'message': "Your account is inactive or may have been deleted."
              };
            }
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
      } else if (response.statusCode == 401 ||
          response.statusCode == 500 ||
          response.statusCode == 404) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        AddUserResponse addUserResponse =
            AddUserResponse.fromJson(responseBody);
        debugPrint("Error: ${addUserResponse.message}");
        return {
          'success': false,
          'message': addUserResponse.message ?? 'Error in response'
        };
      } else {
        return {'failure': true, 'message': 'Something went wrong!'};
        // throw Exception('Failed to add user. Status code: ${response.statusCode}');
      }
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

  PromoterObject _promoter = PromoterObject();
  PromoterObject get promoter => _promoter;

  //fetch promoter
  Future<void> fetchPromoterByUserId(int userId) async {
    String apiUrl = ApiConstant.getPromoterByUserId(userId);
    ApiHelper apiHelper = ApiHelper();

    try {
      var response = await apiHelper.getApi(apiUrl);
      debugPrint("media house by id response::: ${response.body}");

      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.decode(response.body);
        PromoterResponse promoterResponse =
            PromoterResponse.fromJson(responseBody);
        if (promoterResponse.success == true) {
          if (promoterResponse.data!.cast != null) {
            _promoter = promoterResponse.data!.cast!;
            //setValue(_promoter);
            LocalSharePreferences localSharePreferences =
                LocalSharePreferences();
            localSharePreferences.setString(
                SharedPreferencesConstant.currentPromoter,
                jsonEncode(_promoter));
            showToast(promoterResponse.message ?? "");
            notifyListeners();
          } else {
            debugPrint("No data found: ${promoterResponse.message}");
          }
        } else {
          showToast(promoterResponse.message ?? "");
        }
      } else {
        throw Exception(
            'Failed to fetch Media House. Status code: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Error: $error");
      throw Exception('An error occurred while fetching Media House.');
    }
  }

  io.File? _imageFile; // For mobile platforms
  html.File? _webFile; // For web platform
  String? _uploadedImageUrl;
  bool _isUploading = false;

  // Getters
  io.File? get imageFile => _imageFile;
  html.File? get webFile => _webFile;
  String? get uploadedImageUrl => _uploadedImageUrl;
  bool get isUploading => _isUploading;

  // Pick Image
  Future<void> pickImage() async {
    if (kIsWeb) {
      // Web file picker
      final html.FileUploadInputElement uploadInput =
          html.FileUploadInputElement();
      uploadInput.accept = 'image/*';
      uploadInput.click();

      uploadInput.onChange.listen((event) async {
        if (uploadInput.files != null && uploadInput.files!.isNotEmpty) {
          _webFile = uploadInput.files!.first;
          await uploadImage();
          notifyListeners();
        }
      });
    } else {
      // Mobile/desktop file picker
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        _imageFile = io.File(pickedFile.path);
        if (kIsWeb && _webFile != null) {
          await uploadImage();
        }
        notifyListeners();
      }
    }
  }

  // Upload Image
  Future<void> uploadImage() async {
    if ((!kIsWeb && _imageFile == null) || (kIsWeb && _webFile == null)) {
      return; // No file selected
    }

    final url = Uri.parse(ApiConstant.uploadImg);
    _isUploading = true;
    notifyListeners();

    try {
      if (kIsWeb && _webFile != null) {
        // Web upload logic
        final request = http.MultipartRequest('POST', url);
        final reader = html.FileReader();
        reader.readAsArrayBuffer(_webFile!);
        await reader.onLoad.first;

        final byteData = reader.result as List<int>;
        final multipartFile = http.MultipartFile.fromBytes(
          'profilePicture',
          byteData,
          filename: _webFile!.name,
        );

        request.files.add(multipartFile);
        final response = await request.send();

        if (response.statusCode == 200) {
          final responseBody = await response.stream.bytesToString();
          _uploadedImageUrl = jsonDecode(responseBody);
          profileController.text = _uploadedImageUrl!;
        } else if (!kIsWeb && _imageFile != null) {
          // Mobile/desktop upload logic
          final request = http.MultipartRequest('POST', url);
          request.files.add(await http.MultipartFile.fromPath(
            'profilePicture',
            _imageFile!.path,
            //  contentType: MediaType('image', 'jpeg'),
          ));
          final response = await request.send();

          if (response.statusCode == 200) {
            final responseBody = await response.stream.bytesToString();
            _uploadedImageUrl = jsonDecode(responseBody);
            profileController.text = _uploadedImageUrl!;
          }
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error uploading image: $e');
    } finally {
      _isUploading = false;
      notifyListeners();
    }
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
