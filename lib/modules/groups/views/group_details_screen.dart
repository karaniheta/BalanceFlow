import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/custom_text_field.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../bloc/group_bloc.dart';
import '../bloc/group_event.dart';
import '../bloc/group_state.dart';

class GroupDetailsScreen extends StatelessWidget {
  final String groupId;

  const GroupDetailsScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return BlocProvider(
      create: (_) => GroupBloc()..add(FetchGroupDetailsRequested(groupId)),
      child: DefaultTabController(
        length: 5,
        child: BlocConsumer<GroupBloc, GroupState>(
          listener: (context, state) {
            if (state.error != null) {
              showSnackBar(context, state.error!, isError: true);
            }
            if (state.message != null) {
              showSnackBar(context, state.message!);
            }
            if (state.didExitGroup) {
              Navigator.pop(context, true);
            }
          },
          builder: (context, state) {
            final group = state.groupDetails ?? <String, dynamic>{};
            final title = _text(group, [
              'name',
              'groupName',
              'title',
            ], fallback: 'Group');
            final description = _text(group, ['description']);
            final isOwner = _isCurrentUserOwner(
              state.members,
              state.currentUserEmail,
            );

            return Scaffold(
              backgroundColor: retro.backgroundOuter,
              body: RetroResponsiveFrame(
                maxWidth: 660,
                child: Scaffold(
                  backgroundColor: retro.background,
                  appBar: AppBar(
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    backgroundColor: retro.cardElevated,
                    foregroundColor: retro.textPrimary,
                    iconTheme: IconThemeData(color: retro.textPrimary),
                    title: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: retro.textPrimary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    actions: [
                      const ThemeToggleButton(),
                      PopupMenuButton<String>(
                        iconColor: retro.textPrimary,
                        onSelected: (value) {
                          if (value == 'leave') {
                            _confirmGroupAction(
                              context,
                              'Leave group?',
                              () => LeaveGroupRequested(groupId),
                            );
                          }
                          if (value == 'delete') {
                            _confirmGroupAction(
                              context,
                              'Delete group?',
                              () => DeleteGroupRequested(groupId),
                            );
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'leave',
                            child: Text('Leave Group'),
                          ),
                          if (isOwner)
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                'Delete Group',
                                style: TextStyle(
                                  color: retro.coral,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(54),
                      child: Container(
                        decoration: BoxDecoration(
                          color: retro.cardElevated,
                          border: Border(
                            bottom: BorderSide(color: retro.border, width: 1.5),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: retro.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: retro.border, width: 1.4),
                          ),
                          child: TabBar(
                            isScrollable: true,
                            tabAlignment: TabAlignment.start,
                            dividerColor: Colors.transparent,
                            indicatorSize: TabBarIndicatorSize.tab,
                            indicator: BoxDecoration(
                              color: retro.teal,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: retro.border,
                                width: 1.2,
                              ),
                            ),
                            labelColor: retro.onAccent,
                            unselectedLabelColor: retro.textSecondary,
                            labelPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                            ),
                            labelStyle: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                            unselectedLabelStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                            tabs: const [
                              Tab(text: 'Members'),
                              Tab(text: 'Expenses'),
                              Tab(text: 'Balances'),
                              Tab(text: 'Settlements'),
                              Tab(text: 'Activities'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  body: RetroBackdrop(
                    child: state.isLoading && state.groupDetails == null
                        ? Center(
                            child: CircularProgressIndicator(color: retro.teal),
                          )
                        : TabBarView(
                            children: [
                              _MembersTab(
                                groupId: groupId,
                                group: group,
                                members: state.members,
                                description: description,
                                title: title,
                                isOwner: isOwner,
                              ),
                              _ExpensesTab(
                                groupId: groupId,
                                expenses: state.expenses,
                              ),
                              _BalancesTab(balances: state.balances),
                              _SettlementsTab(
                                groupId: groupId,
                                members: state.members,
                                settlements: state.settlements,
                                history: state.settlementHistory,
                              ),
                              _ActivitiesTab(activities: state.activities),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _confirmGroupAction(
    BuildContext context,
    String title,
    GroupEvent Function() eventBuilder,
  ) {
    final retro = context.retro;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: retro.coral,
              foregroundColor: retro.onAccent,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<GroupBloc>().add(eventBuilder());
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

class _MembersTab extends StatelessWidget {
  final String groupId;
  final Map<String, dynamic> group;
  final List<dynamic> members;
  final String description;
  final String title;
  final bool isOwner;

  const _MembersTab({
    required this.groupId,
    required this.group,
    required this.members,
    required this.description,
    required this.title,
    required this.isOwner,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final visibleMembers = members.isNotEmpty
        ? members
        : _list(group, ['members', 'users']);
    final owner = _text(group, [
      'createdByName',
      'ownerName',
      'adminName',
      'createdBy',
      'owner',
    ]);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        _GroupInfoHeader(
          title: title,
          description: description,
          owner: owner,
          membersCount: visibleMembers.length,
        ),
        const SizedBox(height: 16),
        if (isOwner) ...[
          _ActionTile(
            icon: Icons.person_add_alt_1_rounded,
            title: 'Add member',
            subtitle: 'Search and invite by email',
            accentColor: retro.mustard,
            softBgColor: retro.mustardSoft,
            onTap: () => _showAddMemberDialog(context),
          ),
          const SizedBox(height: 16),
        ],
        RetroSectionHeader(
          title: 'Crew Roster',
          badge: '${visibleMembers.length}',
        ),
        if (visibleMembers.isEmpty)
          const RetroEmptyState(
            kind: RetroIllustrationKind.groups,
            title: 'No Members Found',
            subtitle: 'Members added to this group will show up here.',
          )
        else
          ...visibleMembers.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = _asMap(entry.value);
            final user = _memberUser(item);
            final userId = _text(user, [
              'id',
              '_id',
              'userId',
            ], fallback: _text(item, ['userId', 'id', '_id', 'memberId']));
            final name = _text(user, [
              'fullName',
              'name',
              'email',
            ], fallback: 'Member');
            final email = _text(user, ['email']);
            final role = _text(item, [
              'role',
              'tag',
              'memberRole',
            ], fallback: _text(user, ['role'], fallback: 'member'));

            final avatarColors = [
              (retro.tealSoft, retro.teal),
              (retro.mustardSoft, retro.mustard),
              (retro.coralSoft, retro.coral),
            ][idx % 3];

            return RetroCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  RetroAvatar(
                    initials: _initials(name),
                    radius: 21,
                    backgroundColor: avatarColors.$1,
                    foregroundColor:
                        avatarColors.$2 == retro.mustard && !retro.isDark
                            ? retro.textPrimary
                            : avatarColors.$2,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: retro.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _RoleChip(role: role),
                  if (isOwner && userId.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Remove member',
                      icon: Icon(
                        Icons.person_remove_outlined,
                        color: retro.coral,
                        size: 20,
                      ),
                      onPressed: () =>
                          _confirmRemoveMember(context, userId, name),
                    ),
                  ],
                ],
              ),
            );
          }),
      ],
    );
  }

  void _confirmRemoveMember(BuildContext context, String userId, String name) {
    final retro = context.retro;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Remove $name?'),
        content: const Text('Only the group owner can remove members.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: retro.coral,
              foregroundColor: retro.onAccent,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<GroupBloc>().add(
                RemoveGroupMemberRequested(groupId: groupId, userId: userId),
              );
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _memberUser(Map<String, dynamic> member) {
    for (final key in ['user', 'member', 'profile']) {
      final value = member[key];
      if (value is Map<String, dynamic>) return value;
      if (value is Map) return Map<String, dynamic>.from(value);
    }
    return member;
  }

  void _showAddMemberDialog(BuildContext context) {
    final bloc = context.read<GroupBloc>();
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final retro = context.retro;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroStripeBar(height: 5),
            SizedBox(height: 12),
            Text('Add Member'),
          ],
        ),
        content: Form(
          key: formKey,
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Email required'
                      : null,
                  onChanged: (value) => bloc.add(SearchUsersRequested(value)),
                  decoration: InputDecoration(
                    labelText: 'Search by name or email',
                    prefixIcon: Icon(Icons.search_rounded, color: retro.teal),
                  ),
                ),
                BlocBuilder<GroupBloc, GroupState>(
                  bloc: bloc,
                  builder: (context, state) {
                    if (state.searchedUsers.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 180),
                      child: ListView(
                        shrinkWrap: true,
                        children: state.searchedUsers.map((user) {
                          final item = _asMap(user);
                          final email = _text(item, ['email']);
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: RetroAvatar(
                              radius: 17,
                              initials: _initials(
                                _text(item, [
                                  'fullName',
                                  'name',
                                  'email',
                                ], fallback: 'U'),
                              ),
                            ),
                            title: Text(
                              _text(item, [
                                'fullName',
                                'name',
                              ], fallback: email),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: email.isEmpty ? null : Text(email),
                            onTap: email.isEmpty
                                ? null
                                : () {
                                    controller.text = email;
                                    bloc.add(SearchUsersRequested(''));
                                  },
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              bloc.add(
                AddGroupMemberRequested(
                  groupId: groupId,
                  email: controller.text.trim(),
                ),
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _GroupInfoHeader extends StatelessWidget {
  final String title;
  final String description;
  final String owner;
  final int membersCount;

  const _GroupInfoHeader({
    required this.title,
    required this.description,
    required this.owner,
    required this.membersCount,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return RetroCard(
      color: retro.cardElevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RetroStripeBar(height: 5),
          const SizedBox(height: 14),
          Row(
            children: [
              RetroAvatar(
                initials: _initials(title),
                radius: 25,
                backgroundColor: retro.mustardSoft,
                foregroundColor: retro.isDark
                    ? retro.mustard
                    : retro.textPrimary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: retro.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        RetroPillBadge(
                          label: '$membersCount MEMBERS',
                          backgroundColor: retro.tealSoft,
                          foregroundColor: retro.teal,
                        ),
                        if (owner.isNotEmpty)
                          RetroPillBadge(
                            label: 'BY $owner'.toUpperCase(),
                            backgroundColor: retro.card,
                            foregroundColor: retro.textSecondary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(color: retro.divider, height: 1),
            const SizedBox(height: 10),
            Text(
              description,
              style: TextStyle(
                color: retro.textSecondary,
                fontSize: 14.5,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? accentColor;
  final Color? softBgColor;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accentColor,
    this.softBgColor,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final fg = accentColor ?? retro.teal;
    final bg = softBgColor ?? retro.tealSoft;

    return RetroCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      color: retro.card,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: retro.border, width: 1.4),
            ),
            child: Icon(
              icon,
              color: fg == retro.mustard && !retro.isDark
                  ? retro.textPrimary
                  : fg,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: retro.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: retro.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.add_circle_outline_rounded,
            color: onTap == null ? retro.textSecondary : retro.teal,
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String role;

  const _RoleChip({required this.role});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final normalized = role.toLowerCase();
    final isOwner = normalized == 'owner' || normalized == 'admin';
    return RetroPillBadge(
      label: isOwner ? 'OWNER' : 'MEMBER',
      backgroundColor: isOwner ? retro.mustardSoft : retro.cardElevated,
      foregroundColor: isOwner
          ? (retro.isDark ? retro.mustard : retro.textPrimary)
          : retro.textSecondary,
    );
  }
}

class _ExpensesTab extends StatelessWidget {
  final String groupId;
  final List<dynamic> expenses;

  const _ExpensesTab({required this.groupId, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        _ActionTile(
          icon: Icons.receipt_long_rounded,
          title: 'Add expense',
          subtitle: 'Anyone in the group can log a bill',
          accentColor: retro.coral,
          softBgColor: retro.coralSoft,
          onTap: () => _showExpenseDialog(context),
        ),
        const SizedBox(height: 16),
        RetroSectionHeader(
          title: 'Transactions',
          badge: '${expenses.length}',
        ),
        if (expenses.isEmpty)
          const RetroEmptyState(
            kind: RetroIllustrationKind.expenses,
            title: 'No Receipts Logged',
            subtitle: 'Add your first shared expense above to start splitting.',
          )
        else
          ...expenses.map((expense) {
            final item = _asMap(expense);
            final expenseId = _text(item, ['id', '_id', 'expenseId']);
            final title = _text(item, [
              'title',
              'name',
              'description',
            ], fallback: 'Expense');
            final creator = _text(item, [
              'createdByName',
              'paidByName',
              'createdBy',
              'paidBy',
            ]);

            return RetroCard(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: retro.coralSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: retro.border, width: 1.4),
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: retro.coral,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 15.5,
                          ),
                        ),
                        if (creator.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            'Added by $creator',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: retro.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      RetroPillBadge(
                        label: _amount(item, ['amount', 'total']),
                        backgroundColor: retro.mustardSoft,
                        foregroundColor: retro.isDark
                            ? retro.mustard
                            : retro.textPrimary,
                      ),
                      if (expenseId.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () =>
                                  _showExpenseDialog(context, expense: item),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.edit_outlined,
                                  color: retro.teal,
                                  size: 19,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _confirmDeleteExpense(
                                context,
                                expenseId,
                                title,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  color: retro.coral,
                                  size: 19,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  void _showExpenseDialog(
    BuildContext context, {
    Map<String, dynamic>? expense,
  }) {
    final titleController = TextEditingController(
      text: expense == null
          ? ''
          : _text(expense, ['title', 'name', 'description']),
    );
    final amountController = TextEditingController(
      text: expense == null ? '' : _numberText(expense, ['amount', 'total']),
    );
    final formKey = GlobalKey<FormState>();
    final isEditing = expense != null;
    final expenseId = expense == null
        ? ''
        : _text(expense, ['id', '_id', 'expenseId']);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const RetroStripeBar(height: 5),
            const SizedBox(height: 12),
            Text(isEditing ? 'Edit Expense' : 'Add Expense'),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'Title',
                controller: titleController,
                prefixIcon: Icons.description_outlined,
                validator: _required,
              ),
              CustomTextField(
                label: 'Amount',
                controller: amountController,
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Required';
                  }
                  final amount = num.tryParse(value.trim());
                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final title = titleController.text.trim();
              final amount = num.parse(amountController.text.trim());
              if (isEditing) {
                context.read<GroupBloc>().add(
                  UpdateExpenseRequested(
                    groupId: groupId,
                    expenseId: expenseId,
                    title: title,
                    amount: amount,
                  ),
                );
              } else {
                context.read<GroupBloc>().add(
                  CreateExpenseRequested(
                    groupId: groupId,
                    title: title,
                    amount: amount,
                  ),
                );
              }
              Navigator.pop(dialogContext);
            },
            child: Text(isEditing ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteExpense(
    BuildContext context,
    String expenseId,
    String title,
  ) {
    final retro = context.retro;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete $title?'),
        content: const Text('This expense will be removed from the group.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: retro.coral,
              foregroundColor: retro.onAccent,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<GroupBloc>().add(
                DeleteExpenseRequested(groupId: groupId, expenseId: expenseId),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _BalancesTab extends StatelessWidget {
  final List<dynamic> balances;

  const _BalancesTab({required this.balances});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    if (balances.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          RetroEmptyState(
            kind: RetroIllustrationKind.balances,
            title: 'No Balances Calculated',
            subtitle: 'Log expenses to see who paid and who owes what.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: balances.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final item = _asMap(balances[index]);
        final name = _text(item, [
          'userName',
          'name',
          'email',
        ], fallback: 'User');
        final net = _number(item, ['netBalance', 'balance', 'net']);
        final paid = _number(item, ['paid', 'totalPaid']);
        final owes = _number(item, ['owes', 'totalOwes']);
        final totalFlow = paid + owes;
        final paidRatio = totalFlow > 0 ? (paid / totalFlow).clamp(0.0, 1.0) : 0.5;
        final isPositive = net >= 0;
        final netColor = isPositive ? retro.teal : retro.coral;
        final netSoft = isPositive ? retro.tealSoft : retro.coralSoft;

        return RetroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RetroAvatar(
                    initials: _initials(name),
                    radius: 21,
                    backgroundColor: netSoft,
                    foregroundColor: netColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isPositive ? 'Gets back' : 'Owes group',
                          style: TextStyle(
                            color: retro.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RetroPillBadge(
                    label: _amount(item, ['netBalance', 'balance', 'net']),
                    backgroundColor: netSoft,
                    foregroundColor: netColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: retro.coralSoft,
                    border: Border.all(
                      color: retro.border.withValues(alpha: 0.45),
                      width: 1,
                    ),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: paidRatio,
                    child: ColoredBox(color: retro.teal),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _MetricRow(
                label: 'Paid',
                value: _amount(item, ['paid', 'totalPaid']),
                valueColor: retro.teal,
              ),
              _MetricRow(
                label: 'Owes',
                value: _amount(item, ['owes', 'totalOwes']),
                valueColor: retro.coral,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettlementsTab extends StatelessWidget {
  final String groupId;
  final List<dynamic> members;
  final List<dynamic> settlements;
  final List<dynamic> history;

  const _SettlementsTab({
    required this.groupId,
    required this.members,
    required this.settlements,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        RetroCard(
          color: retro.cardElevated,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RetroStripeBar(height: 5),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: retro.mustardSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: retro.border, width: 1.4),
                    ),
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      color: retro.isDark ? retro.mustard : retro.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Suggested settlements',
                          style: TextStyle(
                            color: retro.textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Settle these to square up the group tab',
                          style: TextStyle(
                            color: retro.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.payments_outlined,
          title: 'Settle up',
          subtitle: 'Record a payment between members',
          accentColor: retro.teal,
          softBgColor: retro.tealSoft,
          onTap: members.length < 2
              ? null
              : () => _showSettlementDialog(context),
        ),
        const SizedBox(height: 18),
        RetroSectionHeader(
          title: 'Current Settlements',
          badge: '${settlements.length}',
        ),
        if (settlements.isEmpty)
          const RetroEmptyState(
            kind: RetroIllustrationKind.settlements,
            title: 'All Squared Up!',
            subtitle: 'No pending settlements needed right now.',
          )
        else
          ...settlements.map((s) => _settlementCard(context, s)),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 18),
          RetroSectionHeader(
            title: 'Settlement History',
            badge: '${history.length}',
          ),
          ...history.map((s) => _settlementCard(context, s, isHistory: true)),
        ],
      ],
    );
  }

  Widget _settlementCard(
    BuildContext context,
    dynamic settlement, {
    bool isHistory = false,
  }) {
    final retro = context.retro;
    final item = _asMap(settlement);
    final payer = _text(item, [
      'payerName',
      'fromUserName',
      'from',
      'payer',
      'fromName',
    ], fallback: 'Payer');
    final receiver = _text(item, [
      'receiverName',
      'toUserName',
      'to',
      'receiver',
      'toName',
    ], fallback: 'Receiver');
    final date = _text(item, ['settledAt', 'createdAt', 'timestamp', 'date']);

    return RetroCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isHistory ? retro.tealSoft : retro.mustardSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: retro.border, width: 1.4),
            ),
            child: Icon(
              isHistory
                  ? Icons.check_circle_outline_rounded
                  : Icons.payments_outlined,
              color: isHistory
                  ? retro.teal
                  : (retro.isDark ? retro.mustard : retro.textPrimary),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$payer pays $receiver',
                  style: TextStyle(
                    color: retro.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
                ),
                if (date.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    date,
                    style: TextStyle(
                      color: retro.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          RetroPillBadge(
            label: _amount(item, ['amount']),
            backgroundColor: retro.tealSoft,
            foregroundColor: retro.teal,
          ),
        ],
      ),
    );
  }

  void _showSettlementDialog(BuildContext context) {
    final memberOptions = members
        .map((member) => _memberUser(_asMap(member)))
        .where((member) => _text(member, ['id', '_id', 'userId']).isNotEmpty)
        .toList();
    if (memberOptions.length < 2) return;

    var payerId = _text(memberOptions.first, ['id', '_id', 'userId']);
    var receiverId = _text(memberOptions[1], ['id', '_id', 'userId']);
    var payerName = _text(memberOptions.first, [
      'fullName',
      'name',
      'email',
    ], fallback: 'Payer');
    var receiverName = _text(memberOptions[1], [
      'fullName',
      'name',
      'email',
    ], fallback: 'Receiver');
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RetroStripeBar(height: 5),
              SizedBox(height: 12),
              Text('Settle Up'),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: payerId,
                  decoration: const InputDecoration(labelText: 'Payer'),
                  items: memberOptions.map((member) {
                    final id = _text(member, ['id', '_id', 'userId']);
                    return DropdownMenuItem(
                      value: id,
                      child: Text(_memberLabel(member)),
                    );
                  }).toList(),
                  onChanged: (value) => setDialogState(() {
                    payerId = value ?? payerId;
                    final selected = memberOptions.firstWhere(
                      (member) =>
                          _text(member, ['id', '_id', 'userId']) == payerId,
                      orElse: () => memberOptions.first,
                    );
                    payerName = _text(selected, [
                      'fullName',
                      'name',
                      'email',
                    ], fallback: 'Payer');
                  }),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: receiverId,
                  decoration: const InputDecoration(labelText: 'Receiver'),
                  items: memberOptions.map((member) {
                    final id = _text(member, ['id', '_id', 'userId']);
                    return DropdownMenuItem(
                      value: id,
                      child: Text(_memberLabel(member)),
                    );
                  }).toList(),
                  onChanged: (value) => setDialogState(() {
                    receiverId = value ?? receiverId;
                    final selected = memberOptions.firstWhere(
                      (member) =>
                          _text(member, ['id', '_id', 'userId']) == receiverId,
                      orElse: () => memberOptions[1],
                    );
                    receiverName = _text(selected, [
                      'fullName',
                      'name',
                      'email',
                    ], fallback: 'Receiver');
                  }),
                  validator: (_) =>
                      payerId == receiverId ? 'Choose different members' : null,
                ),
                const SizedBox(height: 4),
                CustomTextField(
                  label: 'Amount',
                  controller: amountController,
                  prefixIcon: Icons.currency_rupee_rounded,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final amount = num.tryParse(value?.trim() ?? '');
                    if (amount == null || amount <= 0) {
                      return 'Enter a valid amount';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(dialogContext);
                context.read<GroupBloc>().add(
                  CreateSettlementRequested(
                    groupId: groupId,
                    payerId: payerId,
                    receiverId: receiverId,
                    payerName: payerName,
                    receiverName: receiverName,
                    amount: num.parse(amountController.text.trim()),
                  ),
                );
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivitiesTab extends StatelessWidget {
  final List<dynamic> activities;

  const _ActivitiesTab({required this.activities});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    if (activities.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          RetroEmptyState(
            kind: RetroIllustrationKind.activities,
            title: 'No Activity Yet',
            subtitle: 'Every group update and settlement will appear in this feed.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: activities.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final item = _asMap(activities[index]);
        final action = _text(item, [
          'action',
          'message',
          'type',
        ], fallback: 'Activity');
        final actor = _text(item, ['createdByName', 'createdBy', 'userName']);
        final time = _text(item, ['createdAt', 'timestamp']);

        return RetroCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: retro.mustardSoft,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: retro.border, width: 1.3),
                ),
                child: Icon(
                  Icons.timeline_rounded,
                  color: retro.isDark ? retro.mustard : retro.textPrimary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      action,
                      style: TextStyle(
                        color: retro.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                    if (actor.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        actor,
                        style: TextStyle(
                          color: retro.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (time.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        time,
                        style: TextStyle(
                          color: retro.textSecondary.withValues(alpha: 0.85),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MetricRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: retro.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: valueColor ?? retro.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'Required' : null;

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

Map<String, dynamic> _memberUser(Map<String, dynamic> member) {
  for (final key in ['user', 'member', 'profile']) {
    final value = member[key];
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
  }
  return member;
}

String _memberLabel(Map<String, dynamic> member) {
  final name = _text(member, ['fullName', 'name', 'email'], fallback: 'Member');
  final email = _text(member, ['email']);
  if (email.isEmpty || email == name) return name;
  return '$name - $email';
}

bool _isCurrentUserOwner(List<dynamic> members, String? currentUserEmail) {
  if (currentUserEmail == null || currentUserEmail.isEmpty) return false;
  for (final member in members) {
    final item = _asMap(member);
    final user = _memberUser(item);
    final email = _text(user, ['email']).toLowerCase();
    final role = _text(
      item,
      ['role', 'tag', 'memberRole'],
      fallback: _text(user, ['role']),
    ).toLowerCase();
    if (email == currentUserEmail.toLowerCase() &&
        (role == 'owner' || role == 'admin')) {
      return true;
    }
  }
  return false;
}

List<dynamic> _list(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is List) return value;
  }
  return <dynamic>[];
}

String _text(
  Map<String, dynamic> map,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = map[key];
    if (value != null && value.toString().isNotEmpty) return value.toString();
  }
  return fallback;
}

String _amount(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is num) return 'Rs. ${value.toStringAsFixed(2)}';
    if (value != null) {
      final parsed = num.tryParse(value.toString());
      if (parsed != null) return 'Rs. ${parsed.toStringAsFixed(2)}';
    }
  }
  return 'Rs. 0.00';
}

double _number(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is num) return value.toDouble();
    if (value != null) return double.tryParse(value.toString()) ?? 0;
  }
  return 0;
}

String _numberText(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is num) return value.toString();
    if (value != null) return value.toString();
  }
  return '';
}

String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return 'G';
  if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
  return '${words[0][0]}${words[1][0]}'.toUpperCase();
}
