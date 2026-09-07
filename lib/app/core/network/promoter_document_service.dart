import 'dart:convert';

import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';

class PromoterDocumentService {
  static const allowedFields = {
    'addressProof',
    'identityProof',
    'bankProof',
    'blankCheck',
    'profilePhoto',
    'adharCard',
    'aadharCard',
    'panCard',
  };

  final ApiHelper _apiHelper;

  PromoterDocumentService({ApiHelper? apiHelper})
      : _apiHelper = apiHelper ?? ApiHelper();

  Future<Map<String, dynamic>> getLoggedInPromoterDetails() async {
    final savedPromoter =
        await LocalSharePreferences.localSharePreferences.getPromoter();
    final promoterId = savedPromoter?.id;
    if (promoterId == null || promoterId <= 0) {
      throw const PromoterDocumentException(
        'Promoter details are unavailable. Please sign in again.',
      );
    }
    return _fetchPromoter(promoterId);
  }

  Future<Map<String, dynamic>> updateDocument({
    required String field,
    required String fileUrl,
  }) async {
    if (!allowedFields.contains(field)) {
      throw const PromoterDocumentException('Unsupported document type.');
    }
    final uri = Uri.tryParse(fileUrl);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      throw const PromoterDocumentException(
        'Document URL was not returned by the server.',
      );
    }

    return _updateField(field, fileUrl);
  }

  Future<Map<String, dynamic>> clearDocument(String field) async {
    if (!allowedFields.contains(field)) {
      throw const PromoterDocumentException('Unsupported document type.');
    }
    return _updateField(field, null);
  }

  Future<Map<String, dynamic>> _updateField(
    String field,
    dynamic value,
  ) async {
    final current = await getLoggedInPromoterDetails();
    final promoterId = _int(current['id']);
    if (promoterId == null || promoterId <= 0) {
      throw const PromoterDocumentException('Invalid promoter ID.');
    }

    final payload = Map<String, dynamic>.from(current);
    payload[field] = value;
    if (field == 'adharCard' || field == 'aadharCard') {
      payload['adharCard'] = value;
      payload['aadharCard'] = value;
    }
    final response = await _apiHelper.putApiWithBody(
      ApiConstant.updatePromoter(promoterId),
      payload,
    );
    final body = _decode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false) {
      throw PromoterDocumentException(
        _errorMessage(response.statusCode, body['message']?.toString()),
      );
    }

    final updated = await _fetchPromoter(promoterId);
    await LocalSharePreferences.localSharePreferences.setPromoter(updated);
    return updated;
  }

  Future<Map<String, dynamic>> _fetchPromoter(int promoterId) async {
    final response = await _apiHelper.getApi(
      ApiConstant.getPromoterByPromoterId(promoterId),
    );
    final body = _decode(response.body);
    if (response.statusCode != 200 || body['success'] == false) {
      throw PromoterDocumentException(
        _errorMessage(response.statusCode, body['message']?.toString()),
      );
    }
    final promoter = _extractPromoter(body);
    if (promoter == null) {
      throw const PromoterDocumentException('Malformed promoter data.');
    }
    return promoter;
  }

  Map<String, dynamic>? _extractPromoter(Map<String, dynamic> body) {
    final data = body['data'];
    if (data is Map) {
      final cast = data['cast'];
      if (cast is Map) return Map<String, dynamic>.from(cast);
      final promoter = data['promoter'] ?? data['Promoter'];
      if (promoter is Map) return Map<String, dynamic>.from(promoter);
      if (data['id'] != null) return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Map<String, dynamic> _decode(String value) {
    try {
      final decoded = jsonDecode(value);
      return decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  int? _int(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  String _errorMessage(int statusCode, String? backendMessage) {
    if (backendMessage?.trim().isNotEmpty == true) return backendMessage!;
    switch (statusCode) {
      case 400:
        return 'Invalid promoter document data.';
      case 401:
        return 'Session expired. Please login again.';
      case 403:
        return 'You are not allowed to update this promoter.';
      case 404:
        return 'Promoter not found.';
      default:
        return 'Promoter details could not be updated. Please try again.';
    }
  }
}

class PromoterDocumentException implements Exception {
  final String message;
  const PromoterDocumentException(this.message);

  @override
  String toString() => message;
}
