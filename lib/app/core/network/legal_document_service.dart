import 'dart:convert';

import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/network/api_helper.dart';
import 'package:promoter_ott/data/models/response/legal_document_urls.dart';

class LegalDocumentService {
  final ApiHelper _apiHelper;

  LegalDocumentService({ApiHelper? apiHelper})
      : _apiHelper = apiHelper ?? ApiHelper();

  Future<LegalDocumentUrls> getLegalDocumentUrls() async {
    final response = await _apiHelper.getApi(ApiConstant.legalDocumentUrls);
    Map<String, dynamic>? body;

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) body = Map<String, dynamic>.from(decoded);
    } catch (_) {}

    if (response.statusCode != 200 ||
        body?['success'] != true ||
        body?['statusCode'] != 200 ||
        body?['data'] is! Map) {
      throw LegalDocumentException(
        body?['message']?.toString() ??
            'Unable to load legal documents. Please try again.',
      );
    }

    return LegalDocumentUrls.fromJson(
      Map<String, dynamic>.from(body!['data'] as Map),
    );
  }
}

class LegalDocumentException implements Exception {
  final String message;
  const LegalDocumentException(this.message);

  @override
  String toString() => message;
}
