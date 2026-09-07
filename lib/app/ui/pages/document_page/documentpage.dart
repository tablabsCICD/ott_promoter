import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:open_file/open_file.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/network/document_upload_service.dart';
import 'package:promoter_ott/app/core/network/promoter_document_service.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  final PromoterDocumentService _promoterDocumentService =
      PromoterDocumentService();
  bool _isLoadingDocuments = true;
  String? _pageError;

  Map<String, Map<String, dynamic>> uploadedDocuments = {
    'Aadhar Card': {
      'field': 'adharCard',
      'file': null,
      'description': 'Aadhar Card identification document.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'PAN Card': {
      'field': 'panCard',
      'file': null,
      'description': 'PAN Card identification document.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Address Proof': {
      'field': 'addressProof',
      'file': null,
      'description': 'Utility bill, rental agreement, or official address proof.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Identity Proof': {
      'field': 'identityProof',
      'file': null,
      'description': 'Government-issued identity document.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Bank Proof': {
      'field': 'bankProof',
      'file': null,
      'description': 'Bank account verification document or statement.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Blank/Canceled Cheque': {
      'field': 'blankCheck',
      'file': null,
      'description': 'Blank or canceled cheque for bank verification.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Profile Photo': {
      'field': 'profilePhoto',
      'file': null,
      'description': 'Current promoter profile photograph.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
  };

  @override
  void initState() {
    super.initState();
    _loadPromoterDocuments();
  }

  Future<void> _loadPromoterDocuments() async {
    if (mounted) {
      setState(() {
        _isLoadingDocuments = true;
        _pageError = null;
      });
    }
    try {
      final promoter =
          await _promoterDocumentService.getLoggedInPromoterDetails();
      if (!mounted) return;
      setState(() {
        for (final document in uploadedDocuments.values) {
          final field = document['field'] as String;
          String url = promoter[field]?.toString().trim() ?? '';
          if (url.isEmpty && (field == 'adharCard' || field == 'aadharCard')) {
            url = promoter['aadharCard']?.toString().trim() ??
                promoter['adharCard']?.toString().trim() ??
                '';
          }
          final validUrl = _hasValidDocument(url) ? url : '';
          document['fileUrl'] = validUrl;
          document['fileName'] = _fileNameFromUrl(validUrl);
          document['fileSize'] = '';
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() => _pageError = error.toString());
      }
    } finally {
      if (mounted) setState(() => _isLoadingDocuments = false);
    }
  }

  String _fileNameFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.pathSegments.isEmpty) return '';
    return Uri.decodeComponent(uri.pathSegments.last);
  }

  bool _hasValidDocument(String? url) {
    final value = url?.trim() ?? '';
    if (value.isEmpty ||
        value.toLowerCase() == 'null' ||
        value.toLowerCase() == 'string') {
      return false;
    }
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> pickDocument(String docType) async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: kIsWeb,
    );
    if (result == null || result.files.isEmpty) return;

    final selected = result.files.single;
    File? file;
    String? uploadedUrl;
    setState(() => uploadedDocuments[docType]!['isUploading'] = true);

    try {
      if (kIsWeb) {
        final bytes = selected.bytes;
        if (bytes == null || bytes.isEmpty) {
          throw StateError('Unable to read the selected PDF.');
        }
        uploadedUrl = await DocumentUploadService.uploadDocumentBytes(
          bytes: bytes,
          fileName: selected.name,
        );
      } else {
        final path = selected.path;
        if (path == null || path.isEmpty) {
          throw StateError('Unable to access the selected PDF.');
        }
        file = File(path);
        uploadedUrl = await uploadDocument(file);
      }

      if (!mounted) return;
      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        final field = uploadedDocuments[docType]!['field'] as String;
        final updatedPromoter = await _promoterDocumentService.updateDocument(
          field: field,
          fileUrl: uploadedUrl,
        );
        if (!mounted) return;
        final savedUrl = updatedPromoter[field]?.toString().trim() ?? '';
        if (!_hasValidDocument(savedUrl)) {
          throw const PromoterDocumentException(
            'Updated document was not returned by the promoter API.',
          );
        }
        setState(() {
          uploadedDocuments[docType]!['file'] = file;
          uploadedDocuments[docType]!['fileName'] = selected.name;
          uploadedDocuments[docType]!['fileSize'] =
              "${(selected.size / 1024).toStringAsFixed(2)} KB";
          uploadedDocuments[docType]!['fileUrl'] = savedUrl;
        });
        CustomToast.show(context, 'Document uploaded successfully.');
      } else {
        throw PromoterDocumentException(
          DocumentUploadService.lastError ?? 'Document upload failed.',
        );
      }
    } catch (error) {
      if (mounted) {
        CustomToast.show(
          context,
          error.toString().replaceFirst('Bad state: ', ''),
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => uploadedDocuments[docType]!['isUploading'] = false);
      }
    }
  }

  Future<void> viewDocument(String docType) async {
    final File? file = uploadedDocuments[docType]!['file'];
    final String fileUrl =
        uploadedDocuments[docType]!['fileUrl']?.toString() ?? '';

    if (!kIsWeb && file != null) {
      await OpenFile.open(file.path);
      return;
    }

    final uri = Uri.tryParse(fileUrl);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: '_blank',
      );
      if (!opened && mounted) {
        CustomToast.show(
          context,
          'Unable to open this document.',
          isSuccess: false,
        );
      }
      return;
    }
    if (mounted) {
      CustomToast.show(
        context,
        'Document is unavailable.',
        isSuccess: false,
      );
    }
  }

  Future<void> removeDocument(String docType) async {
    if (uploadedDocuments[docType]!['isUploading'] == true) return;
    setState(() => uploadedDocuments[docType]!['isUploading'] = true);
    try {
      final field = uploadedDocuments[docType]!['field'] as String;
      await _promoterDocumentService.clearDocument(field);
      if (!mounted) return;
      setState(() {
        uploadedDocuments[docType]!['file'] = null;
        uploadedDocuments[docType]!['fileName'] = '';
        uploadedDocuments[docType]!['fileSize'] = '';
        uploadedDocuments[docType]!['fileUrl'] = '';
      });
      CustomToast.show(context, 'Document removed successfully.');
    } catch (error) {
      if (mounted) {
        CustomToast.show(context, error.toString(), isSuccess: false);
      }
    } finally {
      if (mounted) {
        setState(() => uploadedDocuments[docType]!['isUploading'] = false);
      }
    }
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 60, color: theme.primaryColor),
            const SizedBox(height: 12),
            Text(_pageError!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _loadPromoterDocuments,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var selectedThemeData =
        Provider.of<ThemeProvider>(context, listen: true).getTheme;
    return Scaffold(
      backgroundColor: selectedThemeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Documents'),
        backgroundColor: selectedThemeData.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoadingDocuments
          ? Center(
              child: CircularProgressIndicator(
                color: selectedThemeData.primaryColor,
              ),
            )
          : _pageError != null
              ? _buildErrorState(selectedThemeData)
              : Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: ResponsiveWidget.isDesktop(context)
                ? 3
                : ResponsiveWidget.isTablet(context)
                    ? 3
                    : 1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
          ),
          itemCount: uploadedDocuments.keys.length,
          itemBuilder: (context, index) {
            String docType = uploadedDocuments.keys.elementAt(index);
            final File? file = uploadedDocuments[docType]!['file'];
            final bool hasDocument = file != null ||
                _hasValidDocument(
                  uploadedDocuments[docType]!['fileUrl']?.toString(),
                );
            final bool isUploading =
                uploadedDocuments[docType]!['isUploading'] == true;
            return InkWell(
              onTap: isUploading
                  ? null
                  : () => hasDocument
                      ? viewDocument(docType)
                      : pickDocument(docType),
              child: Card(
                color: selectedThemeData.cardColor,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          // color: selectedThemeData.cardColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            bottomLeft: Radius.circular(15),
                          ),
                        ),
                        child: SingleChildScrollView(
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      isUploading
                                          ? const SizedBox(
                                              height: 40,
                                              width: 40,
                                              child:
                                                  CircularProgressIndicator(),
                                            )
                                          : Icon(
                                              hasDocument
                                                  ? Icons.check_circle
                                                  : Icons.upload_file,
                                              color: hasDocument
                                                  ? Colors.green
                                                  : Colors.grey,
                                              size: 40,
                                            ),
                                      SizedBox(height: 10),
                                      Text(
                                        docType,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        uploadedDocuments[docType]![
                                            'description'],
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.grey),
                                      ),
                                      const SizedBox(height: 8),
                                      OutlinedButton.icon(
                                        onPressed: isUploading
                                            ? null
                                            : () => pickDocument(docType),
                                        icon: Icon(hasDocument
                                            ? Icons.sync
                                            : Icons.upload_file),
                                        label: Text(hasDocument
                                            ? 'Replace Document'
                                            : 'Upload Document'),
                                      ),
                                      // if (file != null) ...[
                                      //   SizedBox(height: 5),
                                      //   Text(
                                      //     "File: ${uploadedDocuments[docType]!['fileName']}",
                                      //     style: TextStyle(
                                      //         fontSize: 12,
                                      //         color: Colors.black87),
                                      //     textAlign: TextAlign.center,
                                      //   ),
                                      //   Text(
                                      //     "Size: ${uploadedDocuments[docType]!['fileSize']}",
                                      //     style: TextStyle(
                                      //       fontSize: 12,
                                      //     ),
                                      //     textAlign: TextAlign.center,
                                      //   ),
                                      // IconButton(
                                      //   icon: Icon(Icons.remove_circle,
                                      //       color: Colors.red),
                                      //   onPressed: () =>
                                      //       removeDocument(docType),
                                      // ),
                                      // ]
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    hasDocument
                        ? Expanded(
                            flex: 2,
                            child: Container(
                              decoration: BoxDecoration(
                                color: selectedThemeData.primaryColor,
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(15),
                                  bottomRight: Radius.circular(15),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Image.asset(
                                        height: 60,
                                        ImageConstant.pdf,
                                      ),
                                    ),
                                    Text(
                                      '${uploadedDocuments[docType]!['fileName']}',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (uploadedDocuments[docType]!['fileSize']
                                        .toString()
                                        .isNotEmpty)
                                      Text(
                                        '(${uploadedDocuments[docType]!['fileSize']})',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    TextButton.icon(
                                      onPressed: isUploading
                                          ? null
                                          : () => viewDocument(docType),
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        color: Colors.white,
                                      ),
                                      label: const Text(
                                        'View Document',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: InkWell(
                                        onTap: () => removeDocument(docType),
                                        child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              border: Border.all(
                                                color: Colors.white,
                                              )),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4, horizontal: 8),
                                            child: Text(
                                              'Remove',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    // IconButton(
                                    //   icon: Icon(
                                    //       Icons.remove_circle_outline_sharp,
                                    //       color: Colors.white),
                                    //   onPressed:
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SizedBox(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
