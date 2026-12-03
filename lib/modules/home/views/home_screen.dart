import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../dashboard/views/alerts_screen.dart';
import '../../groups/views/groups_screen.dart';
import '../../profile/views/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthInitial) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            Routes.LOGIN,
            (route) => false,
          );
        }
      },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: retro.backgroundOuter,
          body: RetroResponsiveFrame(
            maxWidth: 640,
            child: Scaffold(
              backgroundColor: retro.background,
              appBar: AppBar(
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: retro.cardElevated,
                foregroundColor: retro.textPrimary,
                titleSpacing: 16,
                title: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: retro.mustard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: retro.border, width: 1.5),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 18,
                        color: retro.isDark ? retro.onAccent : retro.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BalanceFlow',
                          style: TextStyle(
                            color: retro.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const SizedBox(
                          width: 82,
                          child: RetroStripeBar(height: 4),
                        ),
                      ],
                    ),
                  ],
                ),
                actions: [
                  const ThemeToggleButton(),
                  Padding(
                    padding: const EdgeInsets.only(right: 12, left: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: retro.tealSoft,
                          shape: BoxShape.circle,
                          border: Border.all(color: retro.border, width: 1.4),
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          size: 20,
                          color: retro.teal,
                        ),
                      ),
                    ),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(56),
                  child: Container(
                    decoration: BoxDecoration(
                      color: retro.cardElevated,
                      border: Border(
                        bottom: BorderSide(color: retro.border, width: 1.5),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: retro.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: retro.border, width: 1.4),
                      ),
                      child: TabBar(
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: retro.teal,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: retro.border, width: 1.2),
                        ),
                        labelColor: retro.onAccent,
                        unselectedLabelColor: retro.textSecondary,
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          letterSpacing: 0.2,
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                        tabs: const [
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.groups_rounded, size: 17),
                                SizedBox(width: 6),
                                Text('Groups'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.dashboard_rounded, size: 17),
                                SizedBox(width: 6),
                                Text('Dashboard'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              body: const RetroBackdrop(
                child: TabBarView(
                  children: [
                    GroupsScreen(showAppBar: false),
                    AlertsScreen(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
