import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/graph_provider.dart';
import 'package:promoter_ott/app/provider/summary_access_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/components/buildList.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/components/stat_tile.dart';
import 'package:promoter_ott/app/ui/pages/promoter_summary_listpage.dart/promoter_summary_list.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class RequestPromoterDetailPage extends StatefulWidget {
  final PromoterObject promoter;

  const RequestPromoterDetailPage({super.key, required this.promoter});

  @override
  State<RequestPromoterDetailPage> createState() =>
      _RequestPromoterDetailPageState();
}

class _RequestPromoterDetailPageState extends State<RequestPromoterDetailPage> {
  List<Map<String, dynamic>> graphData = [];
  String selectedRange = 'W';
  bool isLoading = false;
  DateTimeRange? customRange;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      updateData();
      fetchGraphData(range: 'W'); // Default graph data on page load
    });
  }

  void updateData() {
    final code = widget.promoter.userId?.refferCode;
    Provider.of<PromoterProvider>(context, listen: false)
        .getPromotersByUserReferalCode(code ?? '');
    Provider.of<PromoterProvider>(context, listen: false)
        .getUsersByUserReferalCode(code ?? '');
  }

  Future<void> fetchGraphData({
    required String range,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final userIdhh = widget.promoter.userId?.id;

    setState(() => isLoading = true);

    final data = await GraphProvider.getTotalPromotersRevenueByUserId(
      userId: userIdhh.toString(),
      startDate: startDate,
      endDate: endDate,
      isWeek: range == 'W',
      isMonth: range == 'M',
      isYear: range == 'Y',
    );

    setState(() {
      graphData = data;
      selectedRange = range;
      isLoading = false;
    });
  }

  // Show reason input dialog
  Future<void> showReasonDialog(BuildContext context) async {
    final TextEditingController reasonController = TextEditingController();
    final provider = Provider.of<SummaryAccessProvider>(context, listen: false);
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Request Promoters Summary"),
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: ResponsiveWidget.isMobile(context) ? 18 : 24,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width:
                    ResponsiveWidget.isMobile(context) ? double.infinity : 400,
                child: Text(
                  'Once approved, you will be able to view the recipient promoter’s profile only one time.',
                  style: TextStyle(
                    color: theme.primaryColor,
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              TextFormField(
                controller: reasonController,
                cursorColor: theme.primaryColor,
                maxLength: 250,
                maxLines: 3,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.cardColor,
                  hintText: 'Enter a brief reason',
                  hintStyle: const TextStyle(fontSize: 14),
                  // Border properties
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Colors.grey[400]!), // Default border color
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Colors.grey[400]!), // Border color when enabled
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: theme.primaryColor,
                        width: 2), // Border color when focused
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text(
                "Cancel",
                style: TextStyle(color: theme.canvasColor, fontSize: 14),
              ),
            ),
            TextButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) {
                  CustomToast.show(context, 'Please enter a reason',
                      isSuccess: false);
                  return;
                }
                Navigator.pop(context, reasonController.text.trim());
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PromoterSummaryList(),
                  ),
                );
                //pop again and then navigate
              },
              child: Text(
                "Ask",
                style: TextStyle(color: theme.primaryColor, fontSize: 14),
              ),
            ),
          ],
        );
      },
    );

    // Handle after dialog closes
    if (result != null && result.isNotEmpty) {
      await provider.requestAccess(
        widget.promoter.id!,
        result,
      );
      CustomToast.show(context, 'Request sent successfully.', isSuccess: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;
    final user = widget.promoter.userId;
    final promoterProvider = Provider.of<PromoterProvider>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text(
          'Joining Date: ${widget.promoter.createdDate?.toString().split(" ").first ?? "-"}',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        elevation: 0,
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 40),
          Hero(
            tag: widget.promoter.promoterName.toString(),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: theme.cardColor,
              backgroundImage: (user!.profilePhoto?.isNotEmpty ?? false)
                  ? NetworkImage(user.profilePhoto!)
                  : AssetImage(ImageConstant.profile),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${user?.firstName ?? ""} ${user?.lastName ?? ""}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            '${widget.promoter.level} Level Promoter',
            style: const TextStyle(fontSize: 20, color: Colors.grey),
          ),
          // Text(
          //   '${user?.mobileNumber} | ${user?.emailId}',
          //   style: const TextStyle(fontSize: 16, color: Colors.grey),
          // ),
          const SizedBox(height: 10),
          Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      StatTile(
                          label: 'Refer', value: promoterProvider.refer ?? ''),
                      StatTile(
                          label: 'Incentive',
                          value: promoterProvider.incentive ?? ''),
                      StatTile(
                          label: 'Revenue',
                          value: promoterProvider.revenue ?? ''),
                    ],
                  ),
                  const Divider(height: 32, thickness: 1),
                  SizedBox(
                    height: 300,
                    width: double.infinity,
                    child: BuildList(widget.promoter),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                    child: Container(
                      alignment: Alignment.center,
                      color: Colors.black.withOpacity(0.2),
                      child: ElevatedButton(
                        onPressed: () => showReasonDialog(context),
                        child: Text(
                          'Request Summary',
                          style: TextStyle(
                              color: theme.primaryColor, fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
