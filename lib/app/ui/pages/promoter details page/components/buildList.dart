import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/PromoterProvider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/data/models/entity/promoter.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class BuildList extends StatefulWidget {
  final PromoterObject promoter;

  const BuildList(this.promoter, {super.key});

  @override
  State<BuildList> createState() => _BuildListState();
}

class _BuildListState extends State<BuildList> {
  bool isUser = true;
  bool isPromoter = false;

  @override
  void initState() {
    super.initState();
    getUserData();
  }

  Future<void> getUserData() async {
    final provider = Provider.of<PromoterProvider>(context, listen: false);
    final code = widget.promoter.userId?.refferCode;

    if (code != null && code.isNotEmpty) {
      //log("promoter details list:===== Referral code = $code.");

      await provider.getUsersByUserReferalCode(code);
      await provider.getPromotersByUserReferalCode(code);
    } else {
      //log("promoter details list:===== Referral code is null or empty.");
    }
  }

  List<Widget> buildListItems(PromoterProvider provider, ThemeData theme) {
    if (isUser) {
      if (provider.usersByPromoterCode.isEmpty) {
        return [
          Center(
            child: Column(
              children: [
                SizedBox(
                  height: 80,
                ),
                Text("No users found",
                    style: TextStyle(color: theme.canvasColor)),
              ],
            ),
          ),
        ];
      }
      return provider.usersByPromoterCode.map((user) {
        return GestureDetector(
          onTap: () {},
          child: Card(
            color: theme.cardColor,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.cardColor,
                foregroundImage: NetworkImage(user.profilePhoto!),
                child: Icon(
                  Icons.person,
                  color: theme.scaffoldBackgroundColor,
                ),
              ),
              title: Text('${user.firstName} ${user.lastName}'),
              subtitle:
                  Text('${user.mobileNumber ?? ''} | ${user.emailId ?? ''}'),
            ),
          ),
        );
      }).toList();
    } else if (isPromoter) {
      if (provider.promotersByPromoterCode.isEmpty) {
        return [
          Center(
            child: Column(
              children: [
                SizedBox(
                  height: 80,
                ),
                Text("No promoters found",
                    style: TextStyle(color: theme.canvasColor)),
              ],
            ),
          ),
        ];
      }
      return provider.promotersByPromoterCode.map((promoter) {
        return Card(
          color: theme.cardColor,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.cardColor,
              foregroundImage:
                  NetworkImage(promoter.userId?.profilePhoto ?? ''),
              child: Icon(
                Icons.person,
                color: theme.scaffoldBackgroundColor,
              ),
            ),
            title: promoter.level == 'State'
                ? Text(
                    '${promoter.promoterName ?? 'No Name'} | ${promoter.level} Level - ${promoter.location!.state}')
                : promoter.level == 'District'
                    ? Text(
                        '${promoter.promoterName ?? 'No Name'} | ${promoter.level} Level - ${promoter.location!.district}')
                    : Text(
                        '${promoter.promoterName ?? 'No Name'} | ${promoter.level} Level - ${promoter.location!.taluka}'),
            subtitle: Text(
                '${promoter.userId?.mobileNumber ?? ''} | ${promoter.userId?.emailId ?? ''}'),
          ),
        );
      }).toList();
    }
    return [];
  }

  Widget buildTab(
      String label, bool isSelected, ThemeData theme, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: isSelected ? theme.primaryColor : theme.canvasColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;

    return Container(
      width: ResponsiveWidget.isMobile(context) ? double.infinity : 600,
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(8),
      child: Consumer<PromoterProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  buildTab('Users', isUser, theme, () {
                    setState(() {
                      isUser = true;
                      isPromoter = false;
                    });
                  }),
                  buildTab('Promoters', isPromoter, theme, () {
                    setState(() {
                      isUser = false;
                      isPromoter = true;
                    });
                  }),
                ],
              ),
              const SizedBox(height: 10),
              if (provider.isLoading)
                const Expanded(
                    child: Center(child: CircularProgressIndicator()))
              else if (provider.errorMessage != null)
                Expanded(child: Center(child: Text(provider.errorMessage!)))
              else
                Expanded(
                  child: ListView(
                    children: buildListItems(provider, theme),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
