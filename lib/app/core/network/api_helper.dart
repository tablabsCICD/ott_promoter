import 'dart:convert';

import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:promoter_ott/app/core/storage/storage_service.dart';
import 'package:promoter_ott/data/models/api_response.dart';

class ApiHelper {
  Future<Map<String, String>> _headers({bool includeAuth = true}) async {
    final headers = {"Content-Type": "application/json"};
    if (includeAuth) {
      final token = await StorageService.instance.auth.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers["Authorization"] = "Bearer $token";
      }
    }
    return headers;
  }

  Future<dynamic> getApi(String URL) async {
    final url = Uri.parse(URL);
    var request = await http
        .get(url, headers: await _headers())
        .timeout(Duration(seconds: 10));
    return request;
  }

  Future<dynamic> getApi1(String URL) async {
    final url = Uri.parse(URL);
    var request = await http.get(url, headers: await _headers());
    return request;
  }

  Future<dynamic> deleteApi(String URL) async {
    var request = await http.delete(Uri.parse(URL), headers: await _headers());
    return request;
  }

  Future<dynamic> postApi(String URL) async {
    var request = await http.post(Uri.parse(URL), headers: await _headers());
    return request;
  }

  Future<dynamic> postApiWithBody(
    String url,
    Map<String, dynamic> data, {
    bool includeAuth = true,
  }) async {
    var body = json.encode(data);
    final response = await http.post(
      Uri.parse(url),
      headers: await _headers(includeAuth: includeAuth),
      body: body,
    );
    return response;
  }

  Future<dynamic> putApi(String URL) async {
    var request = await http.put(Uri.parse(URL), headers: await _headers());
    return request;
  }

  Future<dynamic> putApiWithBody(String url, Map<String, dynamic> data) async {
    var body = json.encode(data);
    final response =
        await http.put(Uri.parse(url), headers: await _headers(), body: body);
    return response;
  }

  Future<dynamic> postApiWithoutAuthToken(String URL) async {
    var request = await http.post(Uri.parse(URL));
    return request;
  }

  Future<dynamic> postApiWithoutBodyAndToken(
      String url, Map<String, dynamic> data) async {
    var body = json.encode(data);
    final response = await http.post(Uri.parse(url),
        headers: await _headers(includeAuth: false), body: body);
    return response;
  }

  ApiResponse returnResponse<T>(Response request) {
    if (request.statusCode == 200 ||
        request.statusCode == 400 ||
        request.statusCode == 201) {
      var response = jsonDecode(request.body);
      ApiResponse apiResponseHelper = ApiResponse(request.statusCode, response);
      return apiResponseHelper;
    } else {
      ApiResponse apiResponseHelper = ApiResponse(request.statusCode, null);
      return apiResponseHelper;
    }
  }
}
