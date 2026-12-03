import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/app_bar.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/custom_text_field.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../../profile/views/profile_screen.dart';
import '../bloc/group_bloc.dart';
import '../bloc/group_event.dart';
import '../bloc/group_state.dart';

class GroupsScreen extends StatefulWidget {
  final bool showAppBar;

  const GroupsScreen({super.key, this.showAppBar = true});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return BlocProvider(
      create: (_) => GroupBloc()..add(FetchGroupsRequested()),
      child: BlocConsumer<GroupBloc, GroupState>(
        listener: (context, state) {
          if (state.error != null) {
            showSnackBar(context, state.error!, isError: true);
          }
          if (state.message != null) {
            showSnackBar(context, state.message!);
          }
        },
        builder: (context, state) {
          final query = _searchController.text.trim().toLowerCase();
          final groups = state.groups.where((group) {
            final item = _asMap(group);
            final name = _text(item, ['name', 'groupName', 'title']);
            return query.isEmpty || name.toLowerCase().contains(query);
          }).toList();

          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: widget.showAppBar
                ? CustomAppBar(
                    title: 'Groups',
                    actions: [
                      IconButton(
                        tooltip: 'Profile',
                        icon: const Icon(Icons.account_circle_outlined),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  )
                : null,
            body: RefreshIndicator(
              color: retro.teal,
              backgroundColor: retro.card,
              onRefresh: () async {
                context.read<GroupBloc>().add(FetchGroupsRequested());
                await Future<void>.delayed(const Duration(milliseconds: 350));
              },
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: retro.border.withValues(
                                    alpha: retro.isDark ? 0.35 : 0.12,
                                  ),
                                  blurRadius: 0,
                                  offset: const Offset(3, 3),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              style: TextStyle(
                                color: retro.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              onChanged: (value) => context.read<GroupBloc>().add(
                                SearchGroupsRequested(value.trim()),
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search or start a group...',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: retro.teal,
                                ),
                                suffixIcon: query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear',
                                        icon: Icon(
                                          Icons.close_rounded,
                                          color: retro.textSecondary,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          context.read<GroupBloc>().add(
                                            SearchGroupsRequested(''),
                                          );
                                        },
                                      ),
                                filled: true,
                                fillColor: retro.card,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: retro.border,
                                    width: 1.5,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: retro.border,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: retro.teal,
                                    width: 2.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          RetroSectionHeader(
                            title: 'Your Expense Groups',
                            badge: '${groups.length}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.isLoading && state.groups.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(color: retro.teal),
                      ),
                    )
                  else if (groups.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      sliver: SliverToBoxAdapter(
                        child: RetroEmptyState(
                          kind: RetroIllustrationKind.groups,
                          title: query.isEmpty
                              ? 'No Groups Yet'
                              : 'No Matching Groups',
                          subtitle: query.isEmpty
                              ? 'Tap "New Group" below to spin up a shared tab with friends.'
                              : 'Try another search term or clear the filter.',
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                      sliver: SliverList.separated(
                        itemCount: groups.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) => _GroupCard(
                          group: _asMap(groups[index]),
                          index: index,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            floatingActionButton: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: retro.border.withValues(
                      alpha: retro.isDark ? 0.45 : 0.2,
                    ),
                    blurRadius: 0,
                    offset: const Offset(3, 3),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                backgroundColor: retro.mustard,
                foregroundColor: retro.isDark
                    ? retro.onAccent
                    : retro.textPrimary,
                elevation: 0,
                onPressed: state.isActionLoading
                    ? null
                    : () => _showCreateGroupDialog(context),
                icon: const Icon(Icons.group_add_rounded),
                label: const Text(
                  'New Group',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final retro = context.retro;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const RetroStripeBar(height: 5),
              const SizedBox(height: 12),
              Text(
                'New Group',
                style: TextStyle(
                  color: retro.textPrimary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  label: 'Group name',
                  controller: nameController,
                  prefixIcon: Icons.label_outline_rounded,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Group name required'
                      : null,
                ),
                CustomTextField(
                  label: 'Description',
                  controller: descriptionController,
                  prefixIcon: Icons.notes_rounded,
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
                context.read<GroupBloc>().add(
                  CreateGroupRequested(
                    name: nameController.text.trim(),
                    description: descriptionController.text.trim(),
                  ),
                );
                Navigator.pop(dialogContext);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  final Map<String, dynamic> group;
  final int index;

  const _GroupCard({required this.group, required this.index});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final id = _text(group, ['id', '_id', 'groupId']);
    final name = _text(group, [
      'name',
      'groupName',
      'title',
    ], fallback: 'Untitled group');
    final description = _text(group, ['description']);
    final memberCount = _count(
      group,
      ['memberCount', 'membersCount', 'totalMembers', 'totalMember'],
      ['members', 'users', 'groupMembers', 'memberships'],
    );
    final totalExpenses = _number(group, [
      'totalExpenses',
      'totalExpense',
      'totalAmount',
      'total',
    ]);

    final paletteSet = [
      (retro.tealSoft, retro.teal),
      (retro.mustardSoft, retro.mustard),
      (retro.coralSoft, retro.coral),
    ][index % 3];

    return RetroCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      onTap: id.isEmpty
          ? null
          : () async {
              final didChange = await Navigator.pushNamed(
                context,
                Routes.GROUP_DETAILS,
                arguments: id,
              );
              if (didChange == true && context.mounted) {
                context.read<GroupBloc>().add(FetchGroupsRequested());
              }
            },
      child: Row(
        children: [
          RetroAvatar(
            initials: _initials(name),
            radius: 26,
            backgroundColor: paletteSet.$1,
            foregroundColor: paletteSet.$2 == retro.mustard && !retro.isDark
                ? retro.textPrimary
                : paletteSet.$2,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    color: retro.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.people_alt_outlined,
                      size: 14,
                      color: retro.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$memberCount members',
                      style: TextStyle(
                        color: retro.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      Text(
                        '  •  ',
                        style: TextStyle(color: retro.textSecondary),
                      ),
                      Expanded(
                        child: Text(
                          description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RetroPillBadge(
                label: 'Rs. ${totalExpenses.toStringAsFixed(0)}',
                backgroundColor: retro.tealSoft,
                foregroundColor: retro.teal,
              ),
              const SizedBox(height: 4),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: retro.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return 'G';
  if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
  return '${words[0][0]}${words[1][0]}'.toUpperCase();
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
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

int _count(
  Map<String, dynamic> map,
  List<String> countKeys,
  List<String> listKeys,
) {
  for (final key in countKeys) {
    final value = map[key];
    if (value is num) return value.toInt();
    if (value != null) return int.tryParse(value.toString()) ?? 0;
  }
  for (final key in listKeys) {
    final list = map[key];
    if (list is List) return list.length;
  }
  return 0;
}

double _number(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is num) return value.toDouble();
    if (value != null) return double.tryParse(value.toString()) ?? 0;
  }
  return 0;
}
