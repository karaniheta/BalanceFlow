import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return BlocProvider(
      create: (_) => DashboardBloc()..add(FetchDashboardRequested()),
      child: BlocConsumer<DashboardBloc, DashboardState>(
        listener: (context, state) {
          if (state.error != null) {
            showSnackBar(context, state.error!, isError: true);
          }
          if (state.message != null) {
            showSnackBar(context, state.message!);
          }
        },
        builder: (context, state) {
          final unreadCount = state.notifications
              .where((item) => _asMap(item)['isRead'] != true)
              .length;

          return RefreshIndicator(
            color: retro.teal,
            backgroundColor: retro.card,
            onRefresh: () async {
              context.read<DashboardBloc>().add(FetchDashboardRequested());
              await Future<void>.delayed(const Duration(milliseconds: 350));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                RetroCard(
                  color: retro.cardElevated,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const RetroStripeBar(height: 5),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ledger Overview',
                                  style: TextStyle(
                                    color: retro.textPrimary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Your groups, tabs & recent alerts at a glance',
                                  style: TextStyle(
                                    color: retro.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          RetroPillBadge(
                            label: unreadCount > 0
                                ? '$unreadCount NEW'
                                : 'ALL CLEAR',
                            backgroundColor: unreadCount > 0
                                ? retro.coralSoft
                                : retro.tealSoft,
                            foregroundColor: unreadCount > 0
                                ? retro.coral
                                : retro.teal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SummaryGrid(summary: state.summary),
                if (state.stats.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const RetroSectionHeader(
                    title: 'Community Stats',
                    badge: 'LIVE',
                  ),
                  _StatsStrip(stats: state.stats),
                ],
                const SizedBox(height: 20),
                RetroSectionHeader(
                  title: 'Notifications',
                  badge: state.notifications.isEmpty
                      ? null
                      : '${state.notifications.length}',
                  trailing: TextButton.icon(
                    onPressed: state.notifications.isEmpty
                        ? null
                        : () => context.read<DashboardBloc>().add(
                            MarkAllNotificationsReadRequested(),
                          ),
                    icon: const Icon(Icons.done_all_rounded, size: 17),
                    label: const Text('Mark all read'),
                  ),
                ),
                if (state.isLoading && state.notifications.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(36),
                    child: Center(
                      child: CircularProgressIndicator(color: retro.teal),
                    ),
                  )
                else if (state.notifications.isEmpty)
                  const RetroEmptyState(
                    kind: RetroIllustrationKind.notifications,
                    title: 'Inbox is Quiet',
                    subtitle:
                        'No new alerts or expense pings right now. Pull down to refresh.',
                  )
                else
                  ...state.notifications.map((notification) {
                    final item = _asMap(notification);
                    final id = _text(item, ['id', '_id']);
                    final isRead = item['isRead'] == true;
                    return _NotificationTile(
                      title: _text(item, ['title'], fallback: 'Notification'),
                      message: _text(item, ['message']),
                      date: _text(item, ['createdAt', 'timestamp']),
                      isRead: isRead,
                      onTap: id.isEmpty || isRead
                          ? null
                          : () => context.read<DashboardBloc>().add(
                              MarkNotificationReadRequested(id),
                            ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  final Map<String, dynamic> summary;

  const _SummaryGrid({required this.summary});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final items = [
      _SummaryItem(
        'Groups',
        _number(summary, ['totalGroups']).toStringAsFixed(0),
        Icons.groups_rounded,
        retro.teal,
        retro.tealSoft,
      ),
      _SummaryItem(
        'Expenses',
        _number(summary, ['totalExpenses']).toStringAsFixed(0),
        Icons.receipt_long_rounded,
        retro.mustard,
        retro.mustardSoft,
      ),
      _SummaryItem(
        'Spent',
        'Rs. ${_number(summary, ['totalSpent']).toStringAsFixed(0)}',
        Icons.payments_rounded,
        retro.coral,
        retro.coralSoft,
      ),
      _SummaryItem(
        'Owed',
        'Rs. ${_number(summary, ['totalOwed']).toStringAsFixed(0)}',
        Icons.swap_horiz_rounded,
        retro.teal,
        retro.tealSoft,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final aspectRatio = constraints.maxWidth < 360 ? 1.45 : 1.72;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return RetroCard(
              padding: const EdgeInsets.all(13),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: item.badgeBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: retro.border, width: 1.4),
                    ),
                    child: Icon(item.icon, color: item.accent, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textPrimary,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatsStrip extends StatelessWidget {
  final Map<String, dynamic> stats;

  const _StatsStrip({required this.stats});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final items = [
      _SummaryItem(
        'Users',
        _number(stats, ['totalUsers']).toStringAsFixed(0),
        Icons.people_outline_rounded,
        retro.teal,
        retro.tealSoft,
      ),
      _SummaryItem(
        'Groups',
        _number(stats, ['totalGroups']).toStringAsFixed(0),
        Icons.group_outlined,
        retro.mustard,
        retro.mustardSoft,
      ),
      _SummaryItem(
        'Expenses',
        _number(stats, ['totalExpenses']).toStringAsFixed(0),
        Icons.receipt_long_rounded,
        retro.coral,
        retro.coralSoft,
      ),
      _SummaryItem(
        'Settlements',
        _number(stats, ['totalSettlements']).toStringAsFixed(0),
        Icons.handshake_outlined,
        retro.teal,
        retro.tealSoft,
      ),
    ];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 152,
            child: RetroCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              showOffsetShadow: false,
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: item.badgeBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: retro.border, width: 1.3),
                    ),
                    child: Icon(item.icon, color: item.accent, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: retro.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final String title;
  final String message;
  final String date;
  final bool isRead;
  final VoidCallback? onTap;

  const _NotificationTile({
    required this.title,
    required this.message,
    required this.date,
    required this.isRead,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return RetroCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: isRead ? retro.card : retro.cardElevated,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isRead ? retro.cardElevated : retro.coralSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: retro.border, width: 1.3),
            ),
            child: Icon(
              isRead
                  ? Icons.notifications_none_rounded
                  : Icons.notifications_active_rounded,
              color: isRead ? retro.textSecondary : retro.coral,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: retro.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (!isRead)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: retro.coral,
                          shape: BoxShape.circle,
                          border: Border.all(color: retro.border, width: 1.2),
                        ),
                      ),
                  ],
                ),
                if (message.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(
                      color: retro.textSecondary,
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                ],
                if (date.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    date,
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
  }
}

class _SummaryItem {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final Color badgeBg;

  _SummaryItem(this.label, this.value, this.icon, this.accent, this.badgeBg);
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

double _number(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is num) return value.toDouble();
    if (value != null) return double.tryParse(value.toString()) ?? 0;
  }
  return 0;
}
