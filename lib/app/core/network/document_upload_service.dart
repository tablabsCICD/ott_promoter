import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:promoter_ott/app/core/constant/api_constant.dart';
import 'package:promoter_ott/app/core/storage/storage_service.dart';

Future<String?> uploadDocument(File file, {bool includeAuth = true}) {
  return DocumentUploadService.uploadDocument(
    file,
    includeAuth: includeAuth,
  );
}

class DocumentUploadService {
  static String? lastError;

  static Future<String?> uploadDocument(
    File file, {
    bool includeAuth = true,
  }) async {
    if (kIsWeb) {
      return _fail(
        'Browser uploads must use file bytes instead of a filesystem path.',
      );
    }
    if (!file.existsSync() || file.lengthSync() == 0) {
      return _fail('Invalid file selected.');
    }

    final request = await _baseRequest(includeAuth: includeAuth);
    if (request == null) return null;

    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    return _send(request);
  }

  static Future<String?> uploadDocumentBytes({
    required List<int> bytes,
    required String fileName,
    bool includeAuth = true,
  }) async {
    if (bytes.isEmpty) {
      return _fail('Invalid file selected.');
    }

    final request = await _baseRequest(includeAuth: includeAuth);
    if (request == null) return null;

    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: fileName),
    );
    return _send(request);
  }

  static Future<http.MultipartRequest?> _baseRequest({
    required bool includeAuth,
  }) async {
    lastError = null;
    final token = includeAuth
        ? await StorageService.instance.auth.getAccessToken()
        : null;
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(ApiConstant.uploadDocument),
    );
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = '*/*';
    return request;
  }

  static Future<String?> _send(http.MultipartRequest request) async {
    final stopwatch = Stopwatch()..start();
    final safeHeaders = Map<String, String>.from(request.headers);
    if (safeHeaders.containsKey('Authorization')) {
      safeHeaders['Authorization'] = '<present but hidden>';
    }
    debugPrint('''
========== DOCUMENT UPLOAD REQUEST ==========
METHOD: ${request.method}
API: ${request.url}
HEADERS: $safeHeaders
FILES: ${request.files.map((file) => '${file.field}=${file.filename} (${file.length} bytes)').join(', ')}
=============================================
''');
    try {
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 60));
      final responseBody = await streamedResponse.stream.bytesToString();
      final decoded = _decode(responseBody);
      stopwatch.stop();
      debugPrint('''
========== DOCUMENT UPLOAD RESPONSE =========
API: ${request.url}
STATUS: ${streamedResponse.statusCode}
HEADERS: ${streamedResponse.headers}
DURATION: ${stopwatch.elapsedMilliseconds} ms
BODY: $responseBody
=============================================
''');

      if (streamedResponse.statusCode == 413) {
        return _fail('The selected file is too large.');
      }
      if (streamedResponse.statusCode == 415) {
        return _fail('Unsupported document type.');
      }

      if (_isSuccessStatus(streamedResponse.statusCode) &&
          decoded['success'] == true) {
        final fileUrl = _extractFileUrl(decoded);
        if (fileUrl != null) return fileUrl;
        return _fail('File uploaded but URL was missing from response.');
      }

      return _fail(
        _messageFromBody(decoded) ??
            'File upload failed with status ${streamedResponse.statusCode}.',
      );
    } on TimeoutException catch (error, stackTrace) {
      _logUploadException(request.url, error, stackTrace, stopwatch);
      return _fail('Upload timeout. Please try again.');
    } on SocketException catch (error, stackTrace) {
      _logUploadException(request.url, error, stackTrace, stopwatch);
      return _fail(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (error, stackTrace) {
      _logUploadException(request.url, error, stackTrace, stopwatch);
      return _fail(
        'Network error. Please check your connection and try again.',
      );
    } catch (error, stackTrace) {
      _logUploadException(request.url, error, stackTrace, stopwatch);
      return _fail('File upload failed: $error');
    }
  }

  static void _logUploadException(
    Uri url,
    Object error,
    StackTrace stackTrace,
    Stopwatch stopwatch,
  ) {
    stopwatch.stop();
    debugPrint('''
========== DOCUMENT UPLOAD EXCEPTION ========
API: $url
DURATION: ${stopwatch.elapsedMilliseconds} ms
ERROR: $error
STACK TRACE:
$stackTrace
=============================================
''');
  }

  static Map<String, dynamic> _decode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  static bool _isSuccessStatus(int statusCode) =>
      statusCode >= 200 && statusCode < 300;

  static String? _extractFileUrl(Map<String, dynamic> body) {
    final data = body['data'];
    if (data is Map) {
      final exactUrl = data['fileUrl']?.toString().trim() ?? '';
      if (exactUrl.isNotEmpty) return _normalizeUrl(exactUrl);
    }

    const urlKeys = {
      'fileUrl',
      'url',
      'documentUrl',
      'imageUrl',
      'downloadUrl',
      'path',
      'location',
    };

    String? visit(dynamic value, {bool allowString = false}) {
      if (allowString && value is String && value.trim().isNotEmpty) {
        return _normalizeUrl(value.trim());
      }

      if (value is Map) {
        for (final key in urlKeys) {
          final url = visit(value[key], allowString: true);
          if (url != null) return url;
        }

        for (final nestedValue in value.values) {
          final url = visit(nestedValue);
          if (url != null) return url;
        }
      }

      if (value is List) {
        for (final item in value) {
          final url = visit(item);
          if (url != null) return url;
        }
      }

      return null;
    }

    return visit(body['data'], allowString: true) ?? visit(body);
  }

  static String _normalizeUrl(String url) {
    final parsed = Uri.tryParse(url);
    if (parsed != null && parsed.hasScheme) return url;

    return Uri.parse(ApiConstant.baseUrl).resolve(url).toString();
  }

  static String? _messageFromBody(Map<String, dynamic> body) {
    final messages = <String>[];

    void collect(dynamic value, {String? field}) {
      if (value == null) return;
      if (value is String || value is num || value is bool) {
        final text = value.toString().trim();
        if (text.isNotEmpty && text.toLowerCase() != 'false') {
          messages.add(field == null ? text : '$field: $text');
        }
      } else if (value is List) {
        for (final item in value) {
          collect(item, field: field);
        }
      } else if (value is Map) {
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

  static T? _fail<T>(String message) {
    lastError = message;
    return null;
  }
}
