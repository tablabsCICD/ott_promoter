import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/access_control_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_list_provider.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/components/AddUserPage.dart';
import 'package:promoter_ott/data/models/entity/movie_model.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class ManageUserPage extends StatefulWidget {
  const ManageUserPage({super.key});

  @override
  State<ManageUserPage> createState() => _ManageUserPageState();
}

class _ManageUserPageState extends State<ManageUserPage> {
  final TextEditingController _searchController = TextEditingController();
  List<User> _users = <User>[];
  List<User> _filteredUsers = <User>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUsers();
    });
    _searchController.addListener(_applySearch);
  }

  @override
  void dispose() {
    _searchController.removeListener(_applySearch);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final provider = context.read<UserListProvider>();
    await provider.fetchUsers();
    if (!mounted) return;

    setState(() {
      _users = provider.users;
      _filteredUsers = provider.users;
    });
  }

  void _applySearch() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _users;
        return;
      }

      _filteredUsers = _users.where((user) {
        final location = [
          user.location?.taluka,
          user.location?.district,
          user.location?.state,
          user.location?.country,
        ].whereType<String>().join(', ').toLowerCase();

        return ('${user.firstName ?? ''} ${user.lastName ?? ''}')
                .toLowerCase()
                .contains(query) ||
            (user.mobileNumber ?? '').toLowerCase().contains(query) ||
            (user.emailId ?? '').toLowerCase().contains(query) ||
            (user.refferedBy ?? '').toLowerCase().contains(query) ||
            location.contains(query);
      }).toList();
    });
  }

  Future<void> _openAddUserForm() async {
    await showDialog<void>(
      context: context,
      builder: (_) => Padding(
        padding: EdgeInsets.all(ResponsiveWidget.isMobile(context) ? 8 : 48),
        child: const AddUserPage(),
      ),
    );
    await _loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;
    final accessControlProvider = Provider.of<AccessControlProvider>(context);
    return Consumer<UserListProvider>(
      builder: (context, provider, child) {
        final isLoading = provider.isLoading;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          floatingActionButton: accessControlProvider.canAddUsers
              ? FloatingActionButton(
                  onPressed: _openAddUserForm,
                  backgroundColor: theme.primaryColor,
                  child: const Icon(Icons.add, color: Colors.white),
                )
              : SizedBox(),
          appBar: AppBar(
            toolbarHeight: 62,
            automaticallyImplyLeading: false,
            backgroundColor: theme.scaffoldBackgroundColor,
            title: SizedBox(
              width: ResponsiveWidget.isMobile(context) ? double.infinity : 420,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search users...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _applySearch();
                          },
                          icon: const Icon(Icons.close),
                        )
                      : null,
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: theme.canvasColor.withValues(alpha: 0.2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: theme.canvasColor.withValues(alpha: 0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: theme.primaryColor),
                  ),
                ),
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const avatarRadius = 38.0;

                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_filteredUsers.isEmpty) {
                  return Center(
                    child: Text(
                      _searchController.text.trim().isEmpty
                          ? 'No users available'
                          : 'No users found',
                      style: TextStyle(
                        color: theme.canvasColor.withValues(alpha: 0.75),
                        fontSize: 14,
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  itemCount: _filteredUsers.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 320,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 240,
                  ),
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    return _buildUserCard(
                      user: user,
                      theme: theme,
                      avatarRadius: avatarRadius,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserDetailsPage(
                              user: user,
                              onRemoveUser: () {},
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserCard({
    required User user,
    required ThemeData theme,
    required double avatarRadius,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.canvasColor.withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    backgroundImage: (user.profilePhoto ?? '').isNotEmpty
                        ? NetworkImage(user.profilePhoto!)
                        : null,
                    backgroundColor: theme.canvasColor.withValues(alpha: 0.1),
                    radius: avatarRadius,
                    child: (user.profilePhoto ?? '').isEmpty
                        ? Icon(
                            Icons.person,
                            size: avatarRadius,
                            color: theme.canvasColor.withValues(alpha: 0.75),
                          )
                        : null,
                  ),
                  if (user.verified ?? false)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.scaffoldBackgroundColor,
                        ),
                        child: const Icon(
                          Icons.verified,
                          color: Colors.blue,
                          size: 15,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: theme.canvasColor,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              const SizedBox(height: 8),
              _buildUserInfoRow(
                theme: theme,
                icon: Icons.phone_rounded,
                text: (user.mobileNumber ?? '').isNotEmpty
                    ? user.mobileNumber!
                    : 'N/A',
              ),
              const SizedBox(height: 6),
              _buildUserInfoRow(
                theme: theme,
                icon: Icons.email_outlined,
                text: (user.emailId ?? '').isNotEmpty ? user.emailId! : 'N/A',
              ),
              const SizedBox(height: 6),
              _buildUserInfoRow(
                theme: theme,
                icon: Icons.location_on_outlined,
                text: _locationText(user),
              ),
              const SizedBox(height: 6),
              _buildUserInfoRow(
                theme: theme,
                icon: Icons.person_add_alt_1_outlined,
                text: (user.refferedBy ?? '').isNotEmpty
                    ? user.refferedBy!
                    : 'N/A',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoRow({
    required ThemeData theme,
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: theme.primaryColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: theme.canvasColor.withValues(alpha: 0.75),
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  String _locationText(User user) {
    final locationParts = [
      user.location?.taluka,
      user.location?.district,
      user.location?.state,
      user.location?.country,
    ].where((e) => (e ?? '').trim().isNotEmpty).toList();

    if (locationParts.isEmpty) return 'Unknown Location';
    return locationParts.join(', ');
  }
}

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
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    final userId = widget.user.id;
    if (userId != null) {
      context.read<UserListProvider>().clearContentPurchased();
      context.read<UserListProvider>().getContentPurchasedByUserId(userId);
    }
  }

  void _removeUser() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Remove'),
        content:
            Text('Are you sure you want to remove ${widget.user.firstName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              widget.onRemoveUser();
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  List<MovieModel> _filteredContent(List<MovieModel> content) {
    if (_selectedFilter == 'All') return content;
    return content.where((item) {
      if (_selectedFilter == 'Movie') {
        return (item.type ?? '').toLowerCase() == 'movie';
      }
      if (_selectedFilter == 'Series') {
        return (item.type ?? '').toLowerCase() == 'series';
      }
      return true;
    }).toList();
  }

  String _formatJoinDate(String? dateText) {
    if (dateText == null || dateText.trim().isEmpty) return 'N/A';

    try {
      final maybeMillis = int.tryParse(dateText);
      if (maybeMillis != null) {
        return DateFormat('dd MMM yyyy, hh:mm a')
            .format(DateTime.fromMillisecondsSinceEpoch(maybeMillis));
      }

      final parsed = DateTime.tryParse(dateText);
      if (parsed != null) {
        return DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
      }
    } catch (_) {
      return dateText;
    }

    return dateText;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text(widget.user.firstName ?? 'User Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _removeUser,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                backgroundImage: (widget.user.profilePhoto ?? '').isNotEmpty
                    ? NetworkImage(widget.user.profilePhoto!)
                    : null,
                backgroundColor: theme.canvasColor.withValues(alpha: 0.1),
                radius: 60,
                child: (widget.user.profilePhoto ?? '').isEmpty
                    ? const Icon(Icons.person, size: 56)
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${widget.user.firstName ?? ''} ${widget.user.lastName ?? ''}'
                      .trim()
                      .isEmpty
                  ? 'Unknown User'
                  : '${widget.user.firstName ?? ''} ${widget.user.lastName ?? ''}'
                      .trim(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.canvasColor,
              ),
            ),
            const SizedBox(height: 8),
            _detailText('Email', widget.user.emailId),
            _detailText('Contact', widget.user.mobileNumber),
            _detailText(
              'Location',
              [
                widget.user.location?.state,
                widget.user.location?.district,
                widget.user.location?.taluka,
              ].where((e) => (e ?? '').trim().isNotEmpty).join(', '),
            ),
            _detailText('Referred By', widget.user.refferedBy),
            _detailText('Join Date', _formatJoinDate(widget.user.joinDate)),
            const SizedBox(height: 12),
            Divider(color: theme.canvasColor.withValues(alpha: 0.2)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Purchased Content',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.canvasColor,
                  ),
                ),
                DropdownButton<String>(
                  value: _selectedFilter,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All')),
                    DropdownMenuItem(value: 'Movie', child: Text('Movie')),
                    DropdownMenuItem(value: 'Series', child: Text('Series')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedFilter = value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Consumer<UserListProvider>(
              builder: (context, provider, child) {
                final content = _filteredContent(provider.contentPurchased);
                if (content.isEmpty) {
                  return Text(
                    'No purchased content found',
                    style: TextStyle(
                      color: theme.canvasColor.withValues(alpha: 0.7),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: content.length,
                  itemBuilder: (context, index) {
                    final item = content[index];
                    final status = (item.approvalStatus ?? 'Unknown').trim();

                    return Card(
                      color: theme.cardColor,
                      child: ListTile(
                        title: Text(item.title ?? 'Untitled'),
                        subtitle: Text('Type: ${item.type ?? 'N/A'}'),
                        trailing: Text(
                          status,
                          style: TextStyle(
                            color: status.toLowerCase() == 'approved'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailText(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text('$label: ${(value ?? '').trim().isEmpty ? 'N/A' : value}'),
    );
  }
}
