import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/ticket_raised_provider.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  _HelpSupportPageState createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  final TextEditingController _queryController = TextEditingController();
  File? _selectedImage;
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
      setState(() {
        _queryHistory =
            List<Map<String, dynamic>>.from(json.decode(historyString));
      });
    }
  }

  Future<void> _saveQueryLocally(Map<String, dynamic> newQuery) async {
    setState(() {
      _queryHistory.insert(0, newQuery);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('query_history', json.encode(_queryHistory));
    _queryController.clear();
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> _submitQuery(BuildContext context) async {
    if (_queryController.text.isEmpty) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final ticketProvider =
        Provider.of<TicketRaisedProvider>(context, listen: false);

    final now = DateTime.now();
    final formattedDate = DateFormat('dd/MM/yyyy hh:mm a').format(now);

    final newQuery = {
      'text': _queryController.text,
      'image': _selectedImage?.path,
      // 'mobile number': userProvider.userMobileNumber,
      // 'email': userProvider.userEmail,
      'date': formattedDate,
    };

    await ticketProvider.addTicket(
      description: _queryController.text,
      feedback: _queryController.text,
      //imageFile: _selectedImage,
    );

    await _saveQueryLocally(newQuery);
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> _deleteQuery(int index) async {
    setState(() {
      _queryHistory.removeAt(index);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('query_history', json.encode(_queryHistory));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;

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
                _selectedImage != null
                    ? Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(_selectedImage!, height: 100),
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
                        onTap: _pickImage,
                        child: Container(
                          height: 40,
                          width: 120,
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.primaryColor),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Center(child: Text('Attach Image')),
                        ),
                      ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _submitQuery(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  child: const Text('Submit'),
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
              leading: query['image'] != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(query['image']),
                          width: 50, height: 50, fit: BoxFit.cover),
                    )
                  : Icon(Icons.help_outline, color: theme.primaryColor),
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
        leading: query['image'] != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(File(query['image']),
                    width: 50, height: 50, fit: BoxFit.cover),
              )
            : Icon(Icons.help_outline, color: theme.primaryColor),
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
}
