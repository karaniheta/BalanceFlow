import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/retro_theme.dart';
import 'app/theme/theme_cubit.dart';
import 'modules/auth/bloc/auth_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final initialThemeMode = await ThemeCubit.loadSavedThemeMode();
  runApp(MyApp(initialThemeMode: initialThemeMode));
}

class MyApp extends StatelessWidget {
  final ThemeMode initialThemeMode;

  const MyApp({super.key, this.initialThemeMode = ThemeMode.light});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => ThemeCubit(initialThemeMode)),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'BalanceFlow',
            debugShowCheckedModeBanner: false,
            theme: RetroTheme.light(),
            darkTheme: RetroTheme.dark(),
            themeMode: themeMode,
            initialRoute: kIsWeb ? Routes.LANDING : AppPages.INITIAL,
            routes: AppPages.routes,
          );
        },
      ),
    );
  }
}
