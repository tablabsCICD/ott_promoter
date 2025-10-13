import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/summary_access_provider.dart';
import 'package:promoter_ott/app/ui/pages/promoter%20details%20page/promoter_details_page.dart';
import 'package:provider/provider.dart';

class PromoterSummaryList extends StatefulWidget {
  const PromoterSummaryList({super.key});

  @override
  State<PromoterSummaryList> createState() => _PromoterSummaryListState();
}

class _PromoterSummaryListState extends State<PromoterSummaryList> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<SummaryAccessProvider>(context, listen: false)
            .getRequests()); // promoterId = 1 (example)
  }

  String formatDate(int timestamp) {
    return DateFormat('dd MMM yyyy, hh:mm a')
        .format(DateTime.fromMillisecondsSinceEpoch(timestamp));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        title: const Text("Promoter Access Requests"),
      ),
      body: Consumer<SummaryAccessProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.allRequests.isEmpty) {
            return const Center(child: Text("No requests found"));
          }

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text(
                  "(Once approved, you will be able to view the recipient promoter’s profile only one time.)",
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: provider.allRequests.length,
                    itemBuilder: (context, index) {
                      final request = provider.allRequests[index];
                      return Card(
                        color: theme.cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                            title: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: request.targetPromoter!.promoterName!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        "  (${request.targetPromoter!.level} Level)",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.normal,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 4,
                                ),
                                Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      color: theme.primaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Status : ',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "${request.status}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.normal,
                                          color: theme.canvasColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      color: theme.primaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Requested : ',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: formatDate(request.requestedAt!),
                                        style: TextStyle(
                                          fontWeight: FontWeight.normal,
                                          color: theme.canvasColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (request.approvedAt != null)
                                  Text.rich(
                                    TextSpan(
                                      style: TextStyle(
                                        color: theme.primaryColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.normal,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Approved : ',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text: formatDate(request.approvedAt!),
                                          style: TextStyle(
                                            fontWeight: FontWeight.normal,
                                            color: theme.canvasColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (request.reason != null)
                                  Text.rich(
                                    TextSpan(
                                      style: TextStyle(
                                        color: theme.primaryColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.normal,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Reason : ',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text: request.reason,
                                          style: TextStyle(
                                            fontWeight: FontWeight.normal,
                                            color: theme.canvasColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            trailing: request.status == "APPROVED"
                                ? request.isOpened!
                                    ? Text(
                                        'Viewed',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 14,
                                        ),
                                      )
                                    : ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          foregroundColor:
                                              Colors.white, // text & icon color
                                          backgroundColor: theme
                                              .primaryColor, // button background
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                12), // rounded corners
                                          ),
                                        ),
                                        onPressed: () async {
                                          if (request.status == "APPROVED") {
                                            if (request.isOpened == false) {
                                              // first time → open page and mark opened
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      PromoterDetailsPage(
                                                    promoter:
                                                        request.targetPromoter!,
                                                  ),
                                                ),
                                              );

                                              final result = await provider
                                                  .markOpened(request.id!);
                                              if (!(result["success"] ??
                                                  false)) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                      content: Text(result[
                                                              "message"] ??
                                                          "Something went wrong")),
                                                );
                                              }
                                            } else {
                                              // already opened once
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    "You can view the recipient promoter’s profile only once after approval.",
                                                  ),
                                                ),
                                              );
                                            }
                                          } else if (request.status ==
                                              "PENDING") {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    "This request is still pending approval."),
                                              ),
                                            );
                                          } else if (request.status ==
                                              "REJECTED") {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    "This request has been rejected."),
                                              ),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    "Unknown status. Please try again later."),
                                              ),
                                            );
                                          }
                                        },
                                        child: Text(
                                          'Open',
                                        ),
                                      )
                                : Text(
                                    'Pending',
                                    style: TextStyle(
                                      color: theme.canvasColor,
                                      fontSize: 14,
                                    ),
                                  )
                            // Icon(
                            //   request.status == "APPROVED"
                            //       ? Icons.check_circle
                            //       : Icons.pending,
                            //   color: request.status == "APPROVED"
                            //       ? Colors.green
                            //       : Colors.orange,
                            // ),
                            ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
