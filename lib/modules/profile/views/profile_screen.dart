import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/app_bar.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/custom_text_field.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return BlocProvider(
      create: (_) => ProfileBloc()..add(FetchProfileRequested()),
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.error != null) {
            showSnackBar(context, state.error!, isError: true);
          }
          if (state.message != null) {
            showSnackBar(context, state.message!);
          }
        },
        builder: (context, state) {
          final profile = state.profile ?? <String, dynamic>{};
          final name = _text(profile, ['fullName', 'name'], fallback: 'Heta Karani');
          final email = _text(profile, ['email'], fallback: 'No email found');
          final handle = _text(
            profile,
            ['handle', 'username'],
            fallback: _handleFromName(name),
          );
          final bio = _text(
            profile,
            ['bio', 'about'],
            fallback:
                'Splitting road trips, cafe runs & apartment bills cleanly.',
          );
          final phone = _text(profile, ['phone'], fallback: '+91 98765 43210');
          final city = _text(profile, ['city', 'location'], fallback: 'Mumbai, IN');
          final memberSince = _text(
            profile,
            ['memberSince'],
            fallback: 'Retro Ledger Member',
          );
          final currency = _text(
            profile,
            ['currency'],
            fallback: 'INR (Rs.)',
          );
          final splitPref = _text(
            profile,
            ['splitPreference'],
            fallback: 'Equal Split',
          );
          final stats = _asMap(profile['stats']);

          return Scaffold(
            backgroundColor: retro.backgroundOuter,
            body: RetroResponsiveFrame(
              maxWidth: 640,
              child: Scaffold(
                backgroundColor: retro.background,
                appBar: const CustomAppBar(title: 'Profile'),
                body: RetroBackdrop(
                  child: state.isLoading && state.profile == null
                      ? Center(
                          child: CircularProgressIndicator(color: retro.teal),
                        )
                      : RefreshIndicator(
                          color: retro.teal,
                          backgroundColor: retro.card,
                          onRefresh: () async {
                            context.read<ProfileBloc>().add(
                              FetchProfileRequested(),
                            );
                            await Future<void>.delayed(
                              const Duration(milliseconds: 350),
                            );
                          },
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 44),
                            children: [
                              _ProfileHeroCard(
                                name: name,
                                email: email,
                                handle: handle,
                                bio: bio,
                                memberSince: memberSince,
                              ),
                              if (stats.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                _ProfileStatsRow(stats: stats),
                              ],
                              const SizedBox(height: 22),
                              const RetroSectionHeader(
                                title: 'Personal Details',
                                badge: 'MEMBER CARD',
                              ),
                              _PersonalDetailsCard(
                                email: email,
                                handle: handle,
                                phone: phone,
                                city: city,
                                currency: currency,
                                splitPreference: splitPref,
                              ),
                              const SizedBox(height: 22),
                              const RetroSectionHeader(
                                title: 'Account & Security',
                              ),
                              _ProfileActionTile(
                                icon: Icons.edit_outlined,
                                title: 'Edit name',
                                subtitle: 'Update your display name',
                                accentColor: retro.teal,
                                softBgColor: retro.tealSoft,
                                onTap: state.isSaving
                                    ? null
                                    : () => _showEditNameDialog(context, name),
                              ),
                              const SizedBox(height: 10),
                              _ProfileActionTile(
                                icon: Icons.lock_outline_rounded,
                                title: 'Change password',
                                subtitle: 'Update account security',
                                accentColor: retro.mustard,
                                softBgColor: retro.mustardSoft,
                                onTap: state.isSaving
                                    ? null
                                    : () => _showChangePasswordDialog(context),
                              ),
                              const SizedBox(height: 24),
                              PrimaryButton(
                                text: 'Logout',
                                icon: Icons.logout_rounded,
                                backgroundColor: retro.coralSoft,
                                foregroundColor: retro.coral,
                                onPressed: () => _confirmLogout(context),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroStripeBar(height: 5),
            SizedBox(height: 12),
            Text('Edit Name'),
          ],
        ),
        content: Form(
          key: formKey,
          child: CustomTextField(
            label: 'Full name',
            controller: controller,
            prefixIcon: Icons.person_outline_rounded,
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Name required' : null,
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
              context.read<ProfileBloc>().add(
                UpdateProfileRequested(fullName: controller.text.trim()),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroStripeBar(height: 5),
            SizedBox(height: 12),
            Text('Change Password'),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'Old password',
                controller: oldPasswordController,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
                validator: _required,
              ),
              CustomTextField(
                label: 'New password',
                controller: newPasswordController,
                prefixIcon: Icons.lock_reset_rounded,
                obscureText: true,
                validator: _required,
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
              context.read<ProfileBloc>().add(
                ChangePasswordRequested(
                  oldPassword: oldPasswordController.text,
                  newPassword: newPasswordController.text,
                ),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final retro = context.retro;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: retro.coral,
              foregroundColor: retro.onAccent,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(LogoutRequested());
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  final String name;
  final String email;
  final String handle;
  final String bio;
  final String memberSince;

  const _ProfileHeroCard({
    required this.name,
    required this.email,
    required this.handle,
    required this.bio,
    required this.memberSince,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return RetroCard(
      color: retro.cardElevated,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const RetroStripeBar(height: 6),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: RetroPillBadge(
                  label: memberSince.toUpperCase(),
                  icon: Icons.badge_outlined,
                  backgroundColor: retro.card,
                  foregroundColor: retro.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              RetroPillBadge(
                label: 'VERIFIED',
                icon: Icons.verified_rounded,
                backgroundColor: retro.tealSoft,
                foregroundColor: retro.teal,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Stack(
            clipBehavior: Clip.none,
            children: [
              RetroAvatar(
                initials: _initials(name),
                radius: 42,
                backgroundColor: retro.mustard,
                foregroundColor: retro.isDark
                    ? retro.onAccent
                    : retro.textPrimary,
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: retro.teal,
                    shape: BoxShape.circle,
                    border: Border.all(color: retro.border, width: 1.5),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: retro.onAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: retro.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            handle,
            style: TextStyle(
              color: retro.teal,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            bio,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: retro.textSecondary,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          RetroPillBadge(
            label: email,
            icon: Icons.alternate_email_rounded,
            backgroundColor: retro.card,
            foregroundColor: retro.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _ProfileStatsRow extends StatelessWidget {
  final Map<String, dynamic> stats;

  const _ProfileStatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final groups = _number(stats, ['totalGroups']).toStringAsFixed(0);
    final paid = 'Rs. ${_number(stats, ['totalPaid']).toStringAsFixed(0)}';
    final owed = 'Rs. ${_number(stats, ['totalOwed']).toStringAsFixed(0)}';

    return Row(
      children: [
        Expanded(
          child: _MiniStatCard(
            label: 'GROUPS',
            value: groups,
            icon: Icons.groups_rounded,
            accent: retro.teal,
            softBg: retro.tealSoft,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'PAID',
            value: paid,
            icon: Icons.payments_outlined,
            accent: retro.isDark ? retro.mustard : retro.textPrimary,
            softBg: retro.mustardSoft,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'OWED',
            value: owed,
            icon: Icons.swap_horiz_rounded,
            accent: retro.coral,
            softBg: retro.coralSoft,
          ),
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final Color softBg;

  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.softBg,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return RetroCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: retro.border, width: 1.3),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: retro.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: retro.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalDetailsCard extends StatelessWidget {
  final String email;
  final String handle;
  final String phone;
  final String city;
  final String currency;
  final String splitPreference;

  const _PersonalDetailsCard({
    required this.email,
    required this.handle,
    required this.phone,
    required this.city,
    required this.currency,
    required this.splitPreference,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    final rows = [
      (Icons.alternate_email_rounded, 'Email', email),
      (Icons.tag_rounded, 'Handle', handle),
      (Icons.phone_outlined, 'Phone', phone),
      (Icons.location_on_outlined, 'City', city),
      (Icons.currency_rupee_rounded, 'Currency', currency),
      (Icons.pie_chart_outline_rounded, 'Default Split', splitPreference),
    ];

    return RetroCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: retro.cardElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: retro.border.withValues(alpha: 0.7),
                        width: 1.2,
                      ),
                    ),
                    child: Icon(rows[i].$1, size: 17, color: retro.teal),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      style: TextStyle(
                        color: retro.textSecondary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      rows[i].$3,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: retro.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i < rows.length - 1)
              Divider(color: retro.divider, height: 1),
          ],
        ],
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color accentColor;
  final Color softBgColor;

  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.accentColor,
    required this.softBgColor,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return RetroCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: softBgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: retro.border, width: 1.4),
            ),
            child: Icon(
              icon,
              color: accentColor == retro.mustard && !retro.isDark
                  ? retro.textPrimary
                  : accentColor,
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
                  style: TextStyle(color: retro.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: retro.textSecondary),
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

String _handleFromName(String name) {
  final cleaned = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  return cleaned.isEmpty ? '@member' : '@$cleaned';
}

String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return 'P';
  if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
  return '${words[0][0]}${words[1][0]}'.toUpperCase();
}
