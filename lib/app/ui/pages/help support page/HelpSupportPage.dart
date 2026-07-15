import 'dart:convert';
import 'dart:io' as io;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/network/document_upload_service.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/ticket_raised_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  _HelpSupportPageState createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  final TextEditingController _queryController = TextEditingController();
  io.File? _selectedImage;
  Uint8List? _selectedImageBytes;
  String? _selectedImageUrl;
  bool _isUploading = false;
  List<Map<String, dynamic>> _queryHistory = [];

  @override
  void initState() {
    super.initState();
    _loadQueryHistory();
  }

  Future<void> _loadQueryHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyString = prefs.getString('query_history');
    if (historyString != null) {
      if (!mounted) return;
      setState(() {
        _queryHistory =
            List<Map<String, dynamic>>.from(json.decode(historyString));
      });
    }
  }

  Future<void> _saveQueryLocally(Map<String, dynamic> newQuery) async {
    if (!mounted) return;
    setState(() {
      _queryHistory.insert(0, newQuery);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('query_history', json.encode(_queryHistory));
    _queryController.clear();
    if (!mounted) return;
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
      _selectedImageUrl = null;
    });
  }

  Future<void> _submitQuery(BuildContext context) async {
    if (_queryController.text.isEmpty) return;

    final ticketProvider =
        Provider.of<TicketRaisedProvider>(context, listen: false);
    if (ticketProvider.isSubmitting) return;

    final now = DateTime.now();
    final formattedDate = DateFormat('dd/MM/yyyy hh:mm a').format(now);

    final newQuery = {
      'text': _queryController.text,
      'image': kIsWeb ? null : _selectedImage?.path,
      'imageUrl': _selectedImageUrl,
      // 'mobile number': userProvider.userMobileNumber,
      // 'email': userProvider.userEmail,
      'date': formattedDate,
    };

    final result = await ticketProvider.addTicket(
      description: _queryController.text,
      feedback: _queryController.text,
      image: _selectedImageUrl,
    );

    if (!mounted) return;
    if (!result.created) {
      CustomToast.show(context, result.message, isSuccess: false);
      return;
    }

    await _saveQueryLocally(newQuery);
    if (!mounted) return;
    CustomToast.show(context, result.message, isSuccess: true);
    if (!result.listRefreshed) {
      CustomToast.show(
        context,
        'Ticket created, but the ticket list could not be refreshed.',
        isSuccess: false,
      );
    }
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _isUploading = true;
      });

      try {
        String? uploadedUrl;
        io.File? file;
        Uint8List? imageBytes;

        if (kIsWeb) {
          imageBytes = await pickedFile.readAsBytes();
          uploadedUrl = await DocumentUploadService.uploadDocumentBytes(
            bytes: imageBytes,
            fileName: pickedFile.name,
          );
        } else {
          file = io.File(pickedFile.path);
          uploadedUrl = await uploadDocument(file);
        }

        if (!mounted) return;
        setState(() {
          if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
            _selectedImage = file;
            _selectedImageBytes = imageBytes;
            _selectedImageUrl = uploadedUrl;
          }
        });
      } finally {
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
        }
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
      _selectedImageUrl = null;
    });
  }

  Future<void> _deleteQuery(int index) async {
    if (!mounted) return;
    setState(() {
      _queryHistory.removeAt(index);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('query_history', json.encode(_queryHistory));
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;
    final ticketProvider = context.watch<TicketRaisedProvider>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Help & Support',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        backgroundColor: theme.primaryColor,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: ResponsiveWidget.isMobile(context) ? double.infinity : 500,
            child: Column(
              children: [
                // CustomTextField(
                //   controller: TextEditingController(
                //       text: userProvider.userMobileNumber),
                //   hintText: '',
                //   textInputType: TextInputType.number,
                //   readOnly: true,
                // ),
                // CustomTextField(
                //   controller:
                //       TextEditingController(text: userProvider.userEmail),
                //   hintText: '',
                //   textInputType: TextInputType.emailAddress,
                //   readOnly: true,
                // ),
                CustomTextField(
                  controller: _queryController,
                  hintText: 'Enter your query',
                  textInputType: TextInputType.multiline,
                  maxLine: 3,
                ),
                const SizedBox(height: 10),
                _selectedImage != null || _selectedImageBytes != null
                    ? Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: _selectedImageBytes != null
                                ? Image.memory(
                                    _selectedImageBytes!,
                                    height: 100,
                                  )
                                : Image.file(_selectedImage!, height: 100),
                          ),
                          TextButton.icon(
                            onPressed: _removeImage,
                            icon: Icon(Icons.delete, color: theme.primaryColor),
                            label: Text('Remove',
                                style: TextStyle(color: theme.primaryColor)),
                          ),
                        ],
                      )
                    : InkWell(
                        onTap: _isUploading ? null : _pickImage,
                        child: Container(
                          height: 40,
                          width: 120,
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.primaryColor),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(
                            child: _isUploading
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Attach Image'),
                          ),
                        ),
                      ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _isUploading || ticketProvider.isSubmitting
                      ? null
                      : () => _submitQuery(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  child: ticketProvider.isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Submit'),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: _queryHistory.length,
                    itemBuilder: (context, index) {
                      final query = _queryHistory[index];
                      return _buildQueryCard(context, query, index, theme);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQueryCard(BuildContext context, Map<String, dynamic> query,
      int index, ThemeData theme) {
    return Stack(
      children: [
        InkWell(
          onTap: () => showDialog(
            context: context,
            builder: (_) => _displayDetails(context, query),
          ),
          child: Card(
            color: theme.cardColor,
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              leading: _queryImage(query, theme),
              title: Text(query['text'],
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(query['date'],
                  style: TextStyle(color: Colors.grey[600])),
            ),
          ),
        ),
        Positioned(
          bottom: 1,
          right: 1,
          child: Row(
            children: [
              Icon(Icons.check_circle_outline_outlined,
                  color: Colors.grey[600], size: 18),
              const SizedBox(width: 2),
              Text('sent',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              IconButton(
                icon: Icon(Icons.delete, color: theme.primaryColor, size: 18),
                onPressed: () => _deleteQuery(index),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _displayDetails(BuildContext context, Map<String, dynamic> query) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;

    return AlertDialog(
      backgroundColor: theme.cardColor,
      title: Column(
        children: [
          Text(query['mobile number'] ?? ''),
          Text(query['email'] ?? ''),
        ],
      ),
      titleTextStyle:
          const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      content: ListTile(
        leading: _queryImage(query, theme),
        title: Text(query['text'],
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle:
            Text(query['date'], style: TextStyle(color: Colors.grey[600])),
      ),
      actions: [
        TextButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Close",
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ],
    );
  }

  Widget _queryImage(Map<String, dynamic> query, ThemeData theme) {
    final imagePath = query['image']?.toString();
    final imageUrl = query['imageUrl']?.toString();

    if (!kIsWeb && imagePath != null && imagePath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          io.File(imagePath),
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
      );
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.help_outline, color: theme.primaryColor),
        ),
      );
    }

    return Icon(Icons.help_outline, color: theme.primaryColor);
  }
}
