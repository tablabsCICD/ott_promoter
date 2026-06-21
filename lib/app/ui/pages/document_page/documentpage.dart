import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/core/network/document_upload_service.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class DocumentsPage extends StatefulWidget {
  @override
  _DocumentsPageState createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  Map<String, Map<String, dynamic>> uploadedDocuments = {
    'Business Registration Certificate': {
      'file': null,
      'description': 'Proof of business entity (LLC, Pvt Ltd, Corporation)',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Aadhar Card': {
      'file': null,
      'description': 'Government-issued identity proof for Indian citizens.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'PAN Card': {
      'file': null,
      'description':
          'Permanent Account Number (PAN) card used for tax identification.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Tax Identification Number (TIN) or GST Certificate': {
      'file': null,
      'description':
          'Goods and Services Tax (GST) registration document for businesses.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Bank Details': {
      'file': null,
      'description':
          'Bank account verification document such as a canceled cheque or bank statement.',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Copyright Ownership Proof': {
      'file': null,
      'description':
          'Documents proving ownership or rights to distribute content',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
    'Address Proof': {
      'file': null,
      'description':
          'Utility bills, rental agreements, or official business documents',
      'fileName': '',
      'fileSize': '',
      'fileUrl': '',
      'isUploading': false,
    },
  };

  Future<void> pickDocument(String docType) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      final file = File(result.files.single.path!);
      setState(() {
        uploadedDocuments[docType]!['isUploading'] = true;
      });
      final uploadedUrl = await uploadDocument(file);
      if (!mounted) return;
      setState(() {
        uploadedDocuments[docType]!['isUploading'] = false;
        if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
          uploadedDocuments[docType]!['file'] = file;
          uploadedDocuments[docType]!['fileName'] = result.files.single.name;
          uploadedDocuments[docType]!['fileSize'] =
              "${(result.files.single.size / 1024).toStringAsFixed(2)} KB";
          uploadedDocuments[docType]!['fileUrl'] = uploadedUrl;
        }
      });
    }
  }

  void viewDocument(String docType) {
    File? file = uploadedDocuments[docType]!['file'];
    if (file != null) {
      OpenFile.open(file.path);
    }
  }

  void removeDocument(String docType) {
    setState(() {
      uploadedDocuments[docType]!['file'] = null;
      uploadedDocuments[docType]!['fileName'] = '';
      uploadedDocuments[docType]!['fileSize'] = '';
      uploadedDocuments[docType]!['fileUrl'] = '';
      uploadedDocuments[docType]!['isUploading'] = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    var selectedThemeData =
        Provider.of<ThemeProvider>(context, listen: true).getTheme;
    return Scaffold(
      backgroundColor: selectedThemeData.scaffoldBackgroundColor,
      appBar: AppBar(),
      body: Padding(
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
            File? file = uploadedDocuments[docType]!['file'];
            final bool isUploading =
                uploadedDocuments[docType]!['isUploading'] == true;
            return InkWell(
              onTap: isUploading
                  ? null
                  : () => file != null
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
                                              file != null
                                                  ? Icons.check_circle
                                                  : Icons.upload_file,
                                              color: file != null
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
                    file != null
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
                                    Text(
                                      '(${uploadedDocuments[docType]!['fileSize']})',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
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
