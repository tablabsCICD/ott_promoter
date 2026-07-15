import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:promoter_ott/app/core/network/legal_document_service.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/data/models/response/legal_document_urls.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

enum LegalDocumentType { privacyPolicy, termsAndConditions }

class LegalDocumentViewer extends StatefulWidget {
  final LegalDocumentType documentType;

  const LegalDocumentViewer({
    super.key,
    required this.documentType,
  });

  @override
  State<LegalDocumentViewer> createState() => _LegalDocumentViewerState();
}

class _LegalDocumentViewerState extends State<LegalDocumentViewer> {
  final LegalDocumentService _service = LegalDocumentService();
  Uint8List? _documentBytes;
  String? _error;
  bool _loading = true;
  bool _documentLoading = false;
  int _viewerKey = 0;

  String get _title =>
      widget.documentType == LegalDocumentType.privacyPolicy
          ? 'Privacy Policy'
          : 'Terms & Conditions';

  @override
  void initState() {
    super.initState();
    _loadDocumentUrl();
  }

  Future<void> _loadDocumentUrl() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
        _documentBytes = null;
        _documentLoading = false;
      });
    }

    try {
      final urls = await _service.getLegalDocumentUrls();
      final url = _urlFor(urls);
      if (url.isEmpty) {
        throw LegalDocumentException('$_title is currently unavailable.');
      }
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !uri.hasScheme ||
          (uri.scheme != 'https' && uri.scheme != 'http') ||
          uri.host.isEmpty) {
        throw const LegalDocumentException(
          'Unable to display this document. Please try again.',
        );
      }

      late http.Response response;
      try {
        response = await http.get(uri).timeout(const Duration(seconds: 30));
      } catch (_) {
        throw const LegalDocumentException(
          'Unable to display this document. Please try again.',
        );
      }
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        throw const LegalDocumentException(
          'Unable to display this document. Please try again.',
        );
      }
      final bytes = response.bodyBytes;
      if (bytes.length < 5 ||
          bytes[0] != 0x25 ||
          bytes[1] != 0x50 ||
          bytes[2] != 0x44 ||
          bytes[3] != 0x46 ||
          bytes[4] != 0x2D) {
        throw const LegalDocumentException(
          'Unable to display this document. Please try again.',
        );
      }

      if (!mounted) return;
      setState(() {
        _documentBytes = bytes;
        _documentLoading = true;
        _viewerKey++;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is LegalDocumentException
            ? error.message
            : 'Unable to load legal documents. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _urlFor(LegalDocumentUrls urls) {
    return widget.documentType == LegalDocumentType.privacyPolicy
        ? urls.privacyPolicyUrl
        : urls.termsAndConditionsUrl;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh document',
            onPressed: _loading ? null : _loadDocumentUrl,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _body(theme),
    );
  }

  Widget _body(ThemeData theme) {
    if (_loading) {
      return Center(
        child: CircularProgressIndicator(color: theme.primaryColor),
      );
    }
    if (_error != null) {
      return _errorState(theme, _error!);
    }

    return Stack(
      children: [
        Listener(
          onPointerDown: (_) {},
          child: SfPdfViewer.memory(
            _documentBytes!,
            key: ValueKey(_viewerKey),
            interactionMode: PdfInteractionMode.pan,
            enableTextSelection: false,
            canShowScrollHead: false,
            canShowScrollStatus: false,
            onDocumentLoaded: (_) {
              if (mounted) setState(() => _documentLoading = false);
            },
            onDocumentLoadFailed: (_) {
              if (!mounted) return;
              setState(() {
                _documentLoading = false;
                _error = 'Unable to display this document. Please try again.';
              });
            },
          ),
        ),
        if (_documentLoading)
          ColoredBox(
            color: theme.scaffoldBackgroundColor,
            child: Center(
              child: CircularProgressIndicator(color: theme.primaryColor),
            ),
          ),
      ],
    );
  }


  Widget _errorState(ThemeData theme, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.description_outlined,
                size: 52, color: theme.primaryColor),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _loadDocumentUrl,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
