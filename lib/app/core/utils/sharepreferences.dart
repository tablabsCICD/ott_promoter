import 'dart:convert';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/entity/user.dart';
import '../constant/prefrense_constant.dart';

class LocalSharePreferences {
  static final LocalSharePreferences localSharePreferences =
      LocalSharePreferences._internal();
  factory LocalSharePreferences() {
    return localSharePreferences;
  }
  LocalSharePreferences._internal();
  setString(String key, String val) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(key, val);
  }

  setBool(String key, bool val) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool(key, val);
  }

  Future<String> getString(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key)!;
  }

  Future<bool> getBool(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool val = false;
    if (prefs.getBool(key) != null) {
      val = prefs.getBool(key)!;
    }
    return val;
  }

  Future<User> getLoginData() async {
    String data = await getString(SharedPreferencesConstant.currentUser);
    User user = User.fromJson(jsonDecode(data));
    return user;
  }

  Future<void> setUser(Map<String, dynamic> jsonData) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String userJson = jsonEncode(jsonData);
    await prefs.setString(SharedPreferencesConstant.currentUser, userJson);
  }

  Future<User?> getUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userJson = prefs.getString(SharedPreferencesConstant.currentUser);
    if (userJson != null) {
      Map<String, dynamic> userMap = jsonDecode(userJson);
      return User.fromJson(userMap);
    }
    return null;
  }

  Future<PromoterObject?> getPromoter() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? promoterJson =
        prefs.getString(SharedPreferencesConstant.currentPromoter);
    if (promoterJson != null) {
      Map<String, dynamic> promoterMap = jsonDecode(promoterJson);
      return PromoterObject.fromJson(promoterMap);
    }
    return null;
  }

  Future<void> setPromoter(Map<String, dynamic> promoter) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      SharedPreferencesConstant.currentPromoter,
      jsonEncode(promoter),
    );
  }

  Future<bool> logOut() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.clear();
    setBool(SharedPreferencesConstant.isLogin, false);
    return true;
  }
}
