import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:promoter_ott/app/core/constant/prefrense_constant.dart';
import 'package:promoter_ott/data/models/api_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiHelper {
  Future<Map<String, String>> _headers({bool includeAuth = true}) async {
    final headers = {"Content-Type": "application/json"};
    if (includeAuth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(SharedPreferencesConstant.token);
      if (token != null && token.isNotEmpty) {
        headers["Authorization"] = "Bearer $token";
      }
    }
    return headers;
  }

  Future<dynamic> getApi(String URL) async {
    debugPrint(URL);
    final url = Uri.parse(URL);
    var request = await http
        .get(url, headers: await _headers())
        .timeout(Duration(seconds: 10));
    debugPrint(request.body);
    return request;
  }

  Future<dynamic> getApi1(String URL) async {
    debugPrint(URL);
    final url = Uri.parse(URL);
    var request = await http.get(url, headers: await _headers());
    debugPrint("GETAPI RESPONSE ${request.body}");
    return request;
  }

  Future<dynamic> deleteApi(String URL) async {
    debugPrint(URL);
    var request = await http.delete(Uri.parse(URL), headers: await _headers());
    debugPrint(request.body);
    return request;
  }

  Future<dynamic> postApi(String URL) async {
    debugPrint(URL);
    var request = await http.post(Uri.parse(URL), headers: await _headers());
    debugPrint(request.body);
    return request;
  }

  Future<dynamic> postApiWithBody(String url, Map<String, dynamic> data) async {
    debugPrint(url);
    var body = json.encode(data);
    print(body);
    final response =
        await http.post(Uri.parse(url), headers: await _headers(), body: body);
    debugPrint(response.body);
    return response;
  }

  Future<dynamic> putApi(String URL) async {
    debugPrint(URL);
    var request = await http.put(Uri.parse(URL), headers: await _headers());
    debugPrint(request.body);
    return request;
  }

  Future<dynamic> putApiWithBody(String url, Map<String, dynamic> data) async {
    debugPrint(url);
    var body = json.encode(data);
    debugPrint(body);
    final response =
        await http.put(Uri.parse(url), headers: await _headers(), body: body);
    debugPrint(response.body);
    return response;
  }

  Future<dynamic> postApiWithoutAuthToken(String URL) async {
    debugPrint(URL);
    var request = await http.post(Uri.parse(URL));
    debugPrint(request.body);
    return request;
  }

  Future<dynamic> postApiWithoutBodyAndToken(
      String url, Map<String, dynamic> data) async {
    debugPrint(url);
    var body = json.encode(data);
    debugPrint(body);
    final response = await http.post(Uri.parse(url),
        headers: await _headers(includeAuth: false), body: body);
    debugPrint(response.body);
    return response;
  }

  ApiResponse returnResponse<T>(Response request) {
    if (request.statusCode == 200 ||
        request.statusCode == 400 ||
        request.statusCode == 201) {
      var response1 = request.body;
      print("**************************************$response1");
      var response = jsonDecode(request.body);
      ApiResponse apiResponseHelper = ApiResponse(request.statusCode, response);
      return apiResponseHelper;
    } else {
      ApiResponse apiResponseHelper = ApiResponse(request.statusCode, null);
      return apiResponseHelper;
    }
  }
}
