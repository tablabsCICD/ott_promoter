import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_list_provider.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/components/AddUserPage.dart';
import 'package:promoter_ott/app/widgets/custom_textfield.dart';
import 'package:promoter_ott/data/models/request/user_request.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ManageUserPage extends StatefulWidget {
  const ManageUserPage({super.key});

  @override
  _ManageUserPageState createState() => _ManageUserPageState();
}

class _ManageUserPageState extends State<ManageUserPage> {
  List<User> users = [];
  List<User> filteredUsers = [];
  final TextEditingController searchController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    searchController.addListener(_filterUsers);
  }

  Future<void> _loadUsers() async {
    final userListProvider =
        Provider.of<UserListProvider>(context, listen: false);

    setState(() {
      isLoading = true;
    });

    await userListProvider.fetchUsers();

    setState(() {
      users = userListProvider.users;
      filteredUsers = userListProvider.users;
      isLoading = false;
    });

    if (userListProvider.error != null) {
      print('Error: ${userListProvider.error}');
    }
  }

  void _filterUsers() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredUsers = users.where((user) {
        return '${user.firstName} ${user.lastName}'
                .toLowerCase()
                .contains(query) ||
            user.emailId?.toLowerCase().contains(query) == true ||
            user.mobileNumber?.toLowerCase().contains(query) == true ||
            user.refferedBy?.toLowerCase().contains(query) == true ||
            user.location?.state?.toLowerCase().contains(query) == true ||
            user.location?.district?.toLowerCase().contains(query) == true ||
            user.location?.taluka?.toLowerCase().contains(query) == true;
      }).toList();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: SizedBox(
          width: ResponsiveWidget.isMobile(context) ? double.infinity : 400,
          child: CustomTextField(
            textInputType: TextInputType.text,
            controller: searchController,
            hintText: 'Search users...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: isLoading
          ? GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveWidget.isMobile(context)
                    ? 2
                    : ResponsiveWidget.isTablet(context)
                        ? 3
                        : 5,
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 8.0,
                childAspectRatio:
                    ResponsiveWidget.isMobile(context) ? 2 / 3 : 3 / 4,
              ),
              itemBuilder: (context, index) {
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Shimmer.fromColors(
                    baseColor: theme.cardColor,
                    highlightColor:
                        theme.scaffoldBackgroundColor.withOpacity(0.5),
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(
                          15,
                        ),
                        border: Border.all(
                          color: theme.cardColor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            )
          : filteredUsers.isEmpty
              ? Center(child: Text('No users found'))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: ResponsiveWidget.isMobile(context)
                          ? 2
                          : ResponsiveWidget.isTablet(context)
                              ? 3
                              : 5,
                      crossAxisSpacing: 8.0,
                      mainAxisSpacing: 8.0,
                      childAspectRatio:
                          ResponsiveWidget.isMobile(context) ? 2 / 3 : 3 / 4,
                    ),
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return _buildUserCard(context, user, theme);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.primaryColor,
        tooltip: 'Add User',
        onPressed: () async {
          await showDialog(
              context: context,
              builder: (context) => Padding(
                    padding: EdgeInsets.all(
                        ResponsiveWidget.isMobile(context) ? 5 : 50),
                    child: Container(
                      child: AddUserPage(
                          // onAdd: _onUserPromoter,
                          ),
                    ),
                  ) //AddUserDialog(),
              );
          setState(() {
            _loadUsers();
          });
        },
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _onUserPromoter(UserRequest userRequest) {}

  Widget _buildUserCard(BuildContext context, User user, ThemeData theme) {
    final fullName = '${user.firstName ?? ''} ${user.lastName ?? ''}';
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UserDetailsPage(
            user: user,
            onRemoveUser: () {}, // Hook this to your actual logic
          ),
        ),
      ),
      child: Card(
        color: theme.cardColor,
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Text(user.joinDate ?? '',
                      style: TextStyle(fontSize: 10, color: Colors.grey)),
                ),
                CircleAvatar(
                  backgroundImage: NetworkImage(user.profilePhoto ?? ''),
                  radius: 50,
                ),
                SizedBox(height: 8),
                Text(fullName,
                    style: TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                Text(user.mobileNumber ?? '',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text(user.emailId ?? '',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Location: ${user.location?.taluka ?? ''}',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Invited by: ${user.refferedBy ?? ''}',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

////================================================= DETAILS PAGE ============================================================

class UserDetailsPage extends StatefulWidget {
  final User user;
  final VoidCallback onRemoveUser;

  const UserDetailsPage({
    super.key,
    required this.user,
    required this.onRemoveUser,
  });

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  bool _isLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isLoaded) {
      final provider = Provider.of<UserListProvider>(context, listen: false);
      provider.clearContentPurchased();
      provider.getContentPurchasedByUserId(widget.user.id!);
      _isLoaded = true;
    }
  }

  void _removeUser() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Remove'),
        content: Text(
          'Are you sure you want to remove ${widget.user.firstName} ${widget.user.lastName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              widget.onRemoveUser();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).getTheme;
    final provider = Provider.of<UserListProvider>(context);
    final content = provider.contentPurchased;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text('${widget.user.firstName} ${widget.user.lastName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _removeUser,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                backgroundImage: (widget.user.profilePhoto?.isNotEmpty ?? false)
                    ? NetworkImage(widget.user.profilePhoto!)
                    : const AssetImage('assets/images/default_user.png')
                        as ImageProvider,
                radius: 60,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${widget.user.firstName} ${widget.user.lastName}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Email: ${widget.user.emailId ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Contact: ${widget.user.mobileNumber ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text(
              'Location: ${widget.user.location?.country ?? ''}, '
              '${widget.user.location?.state ?? ''}, '
              '${widget.user.location?.district ?? ''}, '
              '${widget.user.location?.taluka ?? ''}',
            ),
            const SizedBox(height: 8),
            Text('Referred By: ${widget.user.refferedBy ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Join Date: ${widget.user.joinDate ?? 'N/A'}'),
            const Divider(height: 32),
            Text(
              'Purchased Content:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.canvasColor,
              ),
            ),
            const SizedBox(height: 8),
            content.isEmpty
                ? Center(
                    child: Text(
                      'No Purchased Content',
                      style: TextStyle(
                        color: theme.primaryColor,
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: content.length,
                    itemBuilder: (context, index) {
                      final item = content[index];
                      return Card(
                        color: theme.cardColor,
                        child: ListTile(
                          leading: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: CircleAvatar(
                              backgroundColor: theme.scaffoldBackgroundColor,
                              // foregroundImage:
                              //     NetworkImage(item.posterUrlList!.first),
                            ),
                          ),
                          title: Text(item.title ?? 'Untitled'),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          log('${content[0].directorList}');
        }, //_removeUser,
        backgroundColor: Colors.red,
        tooltip: 'Remove User',
        child: const Icon(Icons.delete),
      ),
    );
  }
}
