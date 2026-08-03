import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/provider/access_control_provider.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/provider/user_list_provider.dart';
import 'package:promoter_ott/app/ui/pages/manage%20user%20page/components/AddUserPage.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:promoter_ott/data/models/response/user_content_response.dart';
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
                  prefixIcon: Icon(
                    Icons.search,
                    color: theme.canvasColor,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _applySearch();
                          },
                          icon: Icon(
                            Icons.close,
                            color: theme.canvasColor,
                          ),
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
  String _selectedContentTab = 'Purchased';

  @override
  void initState() {
    super.initState();
    final userId = widget.user.id;
    if (userId != null) {
      context.read<UserListProvider>().clearContentPurchased();
      _loadContent();
    }
  }

  Future<void> _loadContent() async {
    final userId = widget.user.id;
    if (userId == null) return;
    await context.read<UserListProvider>().getContentPurchasedByUserId(
          userId,
          filter: _selectedFilter == 'All' ? null : _selectedFilter,
          contentTab: _selectedContentTab,
        );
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

  List<UserContentItem> _filteredContent(List<UserContentItem> content) {
    if (_selectedFilter == 'All') return content;
    return content.where((item) {
      return item.type.toLowerCase() == _selectedFilter.toLowerCase();
    }).toList();
  }

  String _formatJoinDate(dynamic dateValue) {
    final dateText = dateValue?.toString();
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

  String _formatAmount(num? amount) {
    if (amount == null) return 'N/A';
    return 'Rs. ${amount.toStringAsFixed(2)}';
  }

  String get _fullName {
    final name =
        '${widget.user.firstName ?? ''} ${widget.user.lastName ?? ''}'.trim();
    return name.isEmpty ? 'Unknown User' : name;
  }

  String get _locationText {
    final location = [
      widget.user.location?.state,
      widget.user.location?.district,
      widget.user.location?.taluka,
    ].where((e) => (e ?? '').trim().isNotEmpty).join(', ');
    return location.isEmpty ? 'N/A' : location;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().getTheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: BackButton(color: theme.canvasColor),
        title: Text(_fullName, style: TextStyle(color: theme.canvasColor)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _removeUser,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _profilePanel(theme),
            const SizedBox(height: 18),
            _contentPanel(theme),
          ],
        ),
      ),
    );
  }

  Widget _profilePanel(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.35)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 720;
          final avatar = CircleAvatar(
            backgroundImage: (widget.user.profilePhoto ?? '').isNotEmpty
                ? NetworkImage(widget.user.profilePhoto!)
                : null,
            backgroundColor: Colors.red.withValues(alpha: 0.14),
            radius: isCompact ? 42 : 54,
            child: (widget.user.profilePhoto ?? '').isEmpty
                ? const Icon(Icons.person, color: Colors.red, size: 48)
                : null,
          );

          final details = Column(
            crossAxisAlignment: isCompact
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(
                _fullName,
                textAlign: isCompact ? TextAlign.center : TextAlign.start,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: theme.canvasColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Joined ${_formatJoinDate(widget.user.joinDate)}',
                style: TextStyle(
                  color: theme.canvasColor.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _infoTile(
                    theme,
                    Icons.email_outlined,
                    'Email',
                    widget.user.emailId,
                  ),
                  _infoTile(
                    theme,
                    Icons.phone_outlined,
                    'Contact',
                    widget.user.mobileNumber,
                  ),
                  _infoTile(
                    theme,
                    Icons.location_on_outlined,
                    'Location',
                    _locationText,
                  ),
                  _infoTile(
                    theme,
                    Icons.group_add_outlined,
                    'Referred By',
                    widget.user.refferedBy,
                  ),
                ],
              ),
            ],
          );

          if (isCompact) {
            return Column(
              children: [
                avatar,
                const SizedBox(height: 14),
                details,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatar,
              const SizedBox(width: 20),
              Expanded(child: details),
            ],
          );
        },
      ),
    );
  }

  Widget _contentPanel(ThemeData theme) {
    return Consumer<UserListProvider>(
      builder: (context, provider, child) {
        final purchasedCount = provider.contentPurchased.length;
        final giftedCount = provider.giftedContent.length;
        final sourceContent = _selectedContentTab == 'Purchased'
            ? provider.contentPurchased
            : provider.giftedContent;
        final content = _filteredContent(sourceContent);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.35),
                ),
              ),
              child: Wrap(
                spacing: 14,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.video_library_outlined,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'User Content',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: theme.canvasColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$purchasedCount purchased, $giftedCount gifted',
                            style: TextStyle(
                              color: theme.canvasColor.withValues(alpha: 0.62),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.dividerColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _contentTabButton(theme, 'Purchased'),
                            _contentTabButton(theme, 'Gifted'),
                          ],
                        ),
                      ),
                      _contentFilter(theme),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (content.isEmpty)
              _emptyContentState(theme)
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: content.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  return _contentCard(theme, content[index]);
                },
              ),
          ],
        );
      },
    );
  }

  Widget _infoTile(
    ThemeData theme,
    IconData icon,
    String label,
    String? value,
  ) {
    final text = (value ?? '').trim().isEmpty ? 'N/A' : value!.trim();
    return Container(
      width: 260,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: theme.canvasColor.withValues(alpha: 0.58),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: TextStyle(
                    color: theme.canvasColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contentTabButton(ThemeData theme, String value) {
    final selected = _selectedContentTab == value;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: selected
          ? null
          : () {
              setState(() => _selectedContentTab = value);
              _loadContent();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.red : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: selected ? Colors.white : theme.canvasColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _contentFilter(ThemeData theme) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.35)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedFilter,
          dropdownColor: theme.cardColor,
          iconEnabledColor: theme.canvasColor,
          style: TextStyle(
            color: theme.canvasColor,
            fontWeight: FontWeight.w700,
          ),
          items: const [
            DropdownMenuItem(value: 'All', child: Text('All')),
            DropdownMenuItem(value: 'Movie', child: Text('Movie')),
            DropdownMenuItem(value: 'Series', child: Text('Series')),
            DropdownMenuItem(value: 'Mini Series', child: Text('Mini Series')),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() => _selectedFilter = value);
            _loadContent();
          },
        ),
      ),
    );
  }

  Widget _emptyContentState(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: theme.canvasColor.withValues(alpha: 0.45),
            size: 40,
          ),
          const SizedBox(height: 10),
          Text(
            'No ${_selectedContentTab.toLowerCase()} content found',
            style: TextStyle(
              color: theme.canvasColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _selectedFilter == 'All'
                ? 'This user does not have content in this section.'
                : 'Try changing the content type filter.',
            style: TextStyle(color: theme.canvasColor.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }

  Widget _contentCard(ThemeData theme, UserContentItem item) {
    final status = item.status.trim();
    final statusColor = _statusColor(status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_contentIcon(item.type), color: Colors.red),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: theme.canvasColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    _pill(item.type, Colors.red),
                    _pill(item.source, Colors.blueGrey),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _contentMeta(
                      theme,
                      Icons.payments_outlined,
                      'Amount',
                      _formatAmount(item.amount),
                    ),
                    _contentMeta(
                      theme,
                      Icons.event_outlined,
                      'Date',
                      _formatJoinDate(item.date),
                    ),
                    if ((item.couponCode ?? '').isNotEmpty)
                      _contentMeta(
                        theme,
                        Icons.confirmation_number_outlined,
                        'Coupon',
                        item.couponCode!,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _pill(status, statusColor),
        ],
      ),
    );
  }

  Widget _contentMeta(
    ThemeData theme,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: theme.canvasColor.withValues(alpha: 0.55), size: 17),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: TextStyle(
            color: theme.canvasColor.withValues(alpha: 0.58),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: theme.canvasColor.withValues(alpha: 0.88),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    final value = status.toLowerCase();
    if (value == 'approved' || value == 'active' || value == 'success') {
      return Colors.green;
    }
    if (value == 'inactive' || value == 'failed' || value == 'rejected') {
      return Colors.orange;
    }
    return Colors.amber;
  }

  IconData _contentIcon(String type) {
    switch (type.toLowerCase()) {
      case 'movie':
        return Icons.movie_outlined;
      case 'series':
        return Icons.live_tv_outlined;
      case 'short':
        return Icons.smart_display_outlined;
      case 'music':
        return Icons.music_note_outlined;
      default:
        return Icons.video_library_outlined;
    }
  }
}
