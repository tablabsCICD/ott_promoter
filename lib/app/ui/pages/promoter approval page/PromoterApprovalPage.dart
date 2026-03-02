import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class PromoterApprovalPage extends StatefulWidget {
  final bool showAppBar;
  final String appBarTitle;

  const PromoterApprovalPage({
    super.key,
    this.showAppBar = true,
    this.appBarTitle = 'Promoter Approvals',
  });

  @override
  State<PromoterApprovalPage> createState() => _PromoterApprovalPageState();
}

class _PromoterApprovalPageState extends State<PromoterApprovalPage> {
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPendingPromoters();
    });
  }

  Future<void> _loadPendingPromoters() async {
    if (mounted) {
      setState(() => _isFetching = true);
    }

    try {
      await context.read<PromoterProvider>().fetchPromotersByStatus("PENDING");
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load pending approvals')),
      );
    } finally {
      if (mounted) {
        setState(() => _isFetching = false);
      }
    }
  }

  void _openApprovalDialog(PromoterObject promoter) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return _PromoterApprovalDialog(
          promoter: promoter,
          onDelete: () async {
            try {
              await context
                  .read<PromoterProvider>()
                  .deletePromoters(promoter.id!, dialogContext);
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Promoter deleted successfully')),
              );
            } catch (_) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to delete promoter')),
              );
            }
          },
          onSubmit: (status) async {
            try {
              await context
                  .read<PromoterProvider>()
                  .changePromoterStatus(status, promoter.id!, dialogContext);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Promoter marked as $status')),
              );
            } catch (_) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to update status')),
              );
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedThemeData = context.watch<ThemeProvider>().getTheme;

    final body = Consumer<PromoterProvider>(
      builder: (context, provider, _) {
        final promoters = provider.filteredPromotersByStatus;

        if (_isFetching) {
          return Center(
              child: CircularProgressIndicator(
            color: selectedThemeData.primaryColor,
          ));
        }

        if (promoters.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.notifications_off, size: 80, color: Colors.grey),
                SizedBox(height: 10),
                Text(
                  'No Pending Approvals',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadPendingPromoters,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: promoters.length,
            itemBuilder: (context, index) {
              final promoter = promoters[index];
              return Card(
                color: selectedThemeData.cardColor,
                margin:
                    const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        selectedThemeData.canvasColor.withOpacity(0.1),
                    foregroundImage:
                        NetworkImage(promoter.userId!.profilePhoto ?? ""),
                    child: Icon(
                      Icons.person_2,
                      color: selectedThemeData.canvasColor.withOpacity(0.7),
                    ),
                  ),
                  title: Text(
                    promoter.promoterName ?? 'Unknown Promoter',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: selectedThemeData.canvasColor,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildPromoterLocation(promoter, selectedThemeData),
                      Text(
                        '${promoter.userId?.mobileNumber ?? '-'} | ${promoter.userId?.emailId ?? '-'}',
                        style: TextStyle(
                          color: selectedThemeData.canvasColor,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  trailing: GestureDetector(
                    onTap: () => _openApprovalDialog(promoter),
                    child: Text(
                      'Open',
                      style: TextStyle(
                        color: selectedThemeData.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (!widget.showAppBar) {
      return body;
    }

    return Scaffold(
      backgroundColor: selectedThemeData.scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: selectedThemeData.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          widget.appBarTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPendingPromoters,
          ),
        ],
      ),
      body: body,
    );
  }
}

class _PromoterApprovalDialog extends StatefulWidget {
  final PromoterObject promoter;
  final Future<void> Function() onDelete;
  final Future<void> Function(String status) onSubmit;

  const _PromoterApprovalDialog({
    required this.promoter,
    required this.onDelete,
    required this.onSubmit,
  });

  @override
  State<_PromoterApprovalDialog> createState() =>
      _PromoterApprovalDialogState();
}

class _PromoterApprovalDialogState extends State<_PromoterApprovalDialog> {
  String _status = "APPROVED";
  bool _isSubmitting = false;

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    await widget.onSubmit(_status);
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleDelete() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    await widget.onDelete();
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;
    final promoter = widget.promoter;

    return Dialog(
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: ResponsiveWidget.isMobile(context) ? double.infinity : 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.close, color: theme.canvasColor),
                    onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: theme.primaryColor),
                    onPressed: _isSubmitting ? null : _handleDelete,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promoter.promoterName ?? "-",
                        style: TextStyle(
                          color: theme.canvasColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _buildPromoterLocation(promoter, theme),
                      Text(
                        promoter.userId?.mobileNumber ?? "-",
                        style: TextStyle(color: theme.canvasColor),
                      ),
                      Text(
                        promoter.userId?.emailId ?? "-",
                        style: TextStyle(color: theme.canvasColor),
                      ),
                      Text(
                        promoter.userId?.refferedBy ?? "-",
                        style: TextStyle(color: theme.canvasColor),
                      ),
                    ],
                  )
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey),
                  color: theme.cardColor,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _status,
                    isExpanded: true,
                    dropdownColor: theme.scaffoldBackgroundColor,
                    onChanged: _isSubmitting
                        ? null
                        : (v) {
                            if (v == null) return;
                            setState(() => _status = v);
                          },
                    items: const [
                      DropdownMenuItem(
                          value: "APPROVED", child: Text("Approve")),
                      DropdownMenuItem(
                          value: "PENDING", child: Text("Pending")),
                      DropdownMenuItem(
                          value: "REJECTED", child: Text("Reject")),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                  ),
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          "Submit",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildPromoterLocation(
    PromoterObject promoter, ThemeData selectedThemeData) {
  final level = promoter.level?.toLowerCase();
  final location = promoter.location;

  String subtitle;
  if (level == 'national') {
    subtitle =
        "${promoter.level ?? "Unknown"} Level (${location?.country ?? '-'})";
  } else if (level == 'state') {
    subtitle =
        "${promoter.level ?? "Unknown"} Level (${location?.state ?? '-'})";
  } else if (level == 'district') {
    subtitle =
        "${promoter.level ?? "Unknown"} Level (${location?.district ?? '-'})";
  } else if (level == 'taluka') {
    subtitle =
        "${promoter.level ?? "Unknown"} Level (${location?.taluka ?? '-'})";
  } else {
    subtitle = "Unknown Level";
  }

  return Text(
    subtitle,
    style: TextStyle(
      color: selectedThemeData.canvasColor,
      fontSize: 12,
    ),
  );
}
