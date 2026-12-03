import 'package:balanceflow/app/routes/app_pages.dart';
import 'package:balanceflow/app/theme/retro_theme.dart';
import 'package:balanceflow/app/theme/theme_cubit.dart';
import 'package:balanceflow/app/widgets/retro_surfaces.dart';
import 'package:balanceflow/demo/demo_backend.dart';
import 'package:balanceflow/modules/auth/bloc/auth_bloc.dart';
import 'package:balanceflow/modules/auth/views/login_screen.dart';
import 'package:balanceflow/modules/auth/views/register_screen.dart';
import 'package:balanceflow/modules/groups/views/group_details_screen.dart';
import 'package:balanceflow/modules/home/views/home_screen.dart';
import 'package:balanceflow/modules/profile/views/profile_screen.dart';
import 'package:balanceflow/modules/splash/landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    DemoBackend.instance.reset();
    SharedPreferences.setMockInitialValues({});
  });

  group('ThemeCubit persistence', () {
    test('loads default light mode and persists dark/light toggles', () async {
      final initialMode = await ThemeCubit.loadSavedThemeMode();
      expect(initialMode, ThemeMode.light);

      final cubit = ThemeCubit(initialMode);
      await cubit.toggleTheme();
      expect(cubit.state, ThemeMode.dark);

      final reloadedDark = await ThemeCubit.loadSavedThemeMode();
      expect(reloadedDark, ThemeMode.dark);

      await cubit.setThemeMode(ThemeMode.light);
      expect(cubit.state, ThemeMode.light);

      final reloadedLight = await ThemeCubit.loadSavedThemeMode();
      expect(reloadedLight, ThemeMode.light);
      await cubit.close();
    });
  });

  group('Retro theme UI & toggle', () {
    testWidgets('LoginScreen shows yellow button without club badge or subtitle', (
      WidgetTester tester,
    ) async {
      final themeCubit = ThemeCubit(ThemeMode.light);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AuthBloc()),
            BlocProvider.value(value: themeCubit),
          ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) {
              return MaterialApp(
                theme: RetroTheme.light(),
                darkTheme: RetroTheme.dark(),
                themeMode: mode,
                home: const LoginScreen(),
              );
            },
          ),
        ),
      );

      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(find.text('BALANCEFLOW CLUB'), findsNothing);
      expect(
        find.text('Sign in to check your group tabs & balances.'),
        findsNothing,
      );
      expect(find.text('NIGHT'), findsOneWidget);

      final loginBtn = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(
        loginBtn.style?.backgroundColor?.resolve({}),
        RetroPalette.light.mustard,
      );

      await tester.tap(find.byType(ThemeToggleButton));
      await tester.pumpAndSettle();

      expect(themeCubit.state, ThemeMode.dark);
      expect(find.text('DAY'), findsOneWidget);
      await themeCubit.close();
    });

    testWidgets('RegisterScreen matches Login layout without AppBar', (
      WidgetTester tester,
    ) async {
      final themeCubit = ThemeCubit(ThemeMode.light);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AuthBloc()),
            BlocProvider.value(value: themeCubit),
          ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) {
              return MaterialApp(
                theme: RetroTheme.light(),
                darkTheme: RetroTheme.dark(),
                themeMode: mode,
                home: const RegisterScreen(),
              );
            },
          ),
        ),
      );

      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Join the Crew'), findsOneWidget);
      expect(find.text('Heta Karani'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
      await themeCubit.close();
    });

    testWidgets('LandingScreen renders retro palette in dark mode', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({'balanceflow_theme_mode': 'dark'});
      final savedMode = await ThemeCubit.loadSavedThemeMode();
      final themeCubit = ThemeCubit(savedMode);

      await tester.pumpWidget(
        BlocProvider.value(
          value: themeCubit,
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) {
              return MaterialApp(
                theme: RetroTheme.light(),
                darkTheme: RetroTheme.dark(),
                themeMode: mode,
                home: const LandingScreen(),
              );
            },
          ),
        ),
      );

      expect(find.text('Welcome to\nBalanceFlow'), findsOneWidget);
      expect(find.text('Download App'), findsOneWidget);
      expect(find.text('Continue on Website'), findsOneWidget);
      expect(find.text('DAY'), findsOneWidget);
      await themeCubit.close();
    });
  });

  group('Demo Mode end-to-end flows', () {
    testWidgets('LoginScreen signs in and loads HomeScreen groups & dashboard', (
      WidgetTester tester,
    ) async {
      final themeCubit = ThemeCubit(ThemeMode.light);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AuthBloc()),
            BlocProvider.value(value: themeCubit),
          ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) {
              return MaterialApp(
                theme: RetroTheme.light(),
                darkTheme: RetroTheme.dark(),
                themeMode: mode,
                routes: AppPages.routes,
                home: const LoginScreen(),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text("Goa Road Trip '94"), findsOneWidget);
      expect(find.text('Apartment 4B Utilities'), findsOneWidget);

      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.text('Ledger Overview'), findsOneWidget);
      expect(find.text('SPENT'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Community Stats'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Community Stats'), findsOneWidget);
      await themeCubit.close();
    });

    testWidgets('GroupDetailsScreen displays tabs and adds an expense locally', (
      WidgetTester tester,
    ) async {
      final themeCubit = ThemeCubit(ThemeMode.light);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AuthBloc()),
            BlocProvider.value(value: themeCubit),
          ],
          child: MaterialApp(
            theme: RetroTheme.light(),
            home: const GroupDetailsScreen(groupId: 'g_1'),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text("Goa Road Trip '94"), findsWidgets);
      expect(find.text('Heta Karani'), findsOneWidget);

      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();
      expect(find.text('Beachside Shack Dinner'), findsOneWidget);

      await tester.tap(find.text('Add expense'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Sunset Kayak',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount'),
        '1000',
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Sunset Kayak'), findsOneWidget);

      await tester.tap(find.text('Balances'));
      await tester.pumpAndSettle();
      expect(find.text('Heta Karani'), findsOneWidget);

      await tester.tap(find.text('Settlements'));
      await tester.pumpAndSettle();
      expect(find.text('Suggested settlements'), findsOneWidget);
      await themeCubit.close();
    });

    testWidgets('ProfileScreen displays rich profile info without Theme & Settings', (
      WidgetTester tester,
    ) async {
      final themeCubit = ThemeCubit(ThemeMode.light);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AuthBloc()),
            BlocProvider.value(value: themeCubit),
          ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) {
              return MaterialApp(
                theme: RetroTheme.light(),
                darkTheme: RetroTheme.dark(),
                themeMode: mode,
                home: const ProfileScreen(),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Heta Karani'), findsOneWidget);
      expect(find.text('Theme & Settings'), findsNothing);
      expect(find.text('GROUPS'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Personal Details'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Personal Details'), findsOneWidget);

      await tester.tap(find.byType(ThemeToggleButton));
      await tester.pumpAndSettle();

      expect(themeCubit.state, ThemeMode.dark);
      final persisted = await ThemeCubit.loadSavedThemeMode();
      expect(persisted, ThemeMode.dark);
      await themeCubit.close();
    });
  });
}
