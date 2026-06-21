import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/network/document_upload_service.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:provider/provider.dart';

class UploadSection extends StatefulWidget {
  final String label;

  const UploadSection({required this.label, super.key});

  @override
  _UploadSectionState createState() => _UploadSectionState();
}

class _UploadSectionState extends State<UploadSection> {
  double _uploadProgress = 0.0;
  String _uploadSpeed = "0 KB/s";
  String _estimatedTime = "Calculating...";
  bool _isUploading = false;
  Timer? _timer;
  int fileSize = 0; // File size in KB
  File? selectedFile;
  String? uploadedFileUrl;
  String fileName = "No file selected";

  Future<void> _uploadSelectedFile() async {
    if (selectedFile == null) return;
    _uploadProgress = 0.0;
    _isUploading = true;
    setState(() {});

    _timer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (_uploadProgress < 0.9) {
        _uploadProgress += 0.1;
        _uploadSpeed = "Uploading";
        _estimatedTime = "Please wait";
      }
      setState(() {});
    });

    final uploadedUrl = await uploadDocument(selectedFile!);
    _timer?.cancel();
    if (!mounted) return;

    setState(() {
      uploadedFileUrl = uploadedUrl;
      _uploadProgress = uploadedUrl == null ? 0.0 : 1.0;
      _uploadSpeed = uploadedUrl == null ? "0 KB/s" : "Complete";
      _estimatedTime = uploadedUrl == null ? "Upload failed" : "Done";
      _isUploading = false;
    });
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFile = File(result.files.single.path!);
        fileName = result.files.single.name;
      });
      fileSize = await selectedFile!.length() ~/ 1024; // Convert bytes to KB
      await _uploadSelectedFile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final selectedThemeData = themeProvider.getTheme;
    return Card(
      color: selectedThemeData.cardColor,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _isUploading ? null : _pickFile,
              child: Container(
                height: 55,
                decoration: BoxDecoration(
                  color: selectedThemeData.primaryColor.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    _isUploading
                        ? "Uploading ${widget.label}..."
                        : "Upload ${widget.label}",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text("File: $fileName",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            if (_isUploading) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: _uploadProgress,
                  backgroundColor: Colors.grey[300],
                  color: selectedThemeData.primaryColor,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("${(_uploadProgress * 100).toStringAsFixed(1)}%",
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  Text(_uploadSpeed,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                  Text(_estimatedTime,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                ],
              )
            ],
            if (!_isUploading && selectedFile != null) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      // Open file viewer
                    },
                    child: const Text("View"),
                  ),
                  ElevatedButton(
                    onPressed: _pickFile,
                    child: const Text("Replace"),
                  ),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }
}
