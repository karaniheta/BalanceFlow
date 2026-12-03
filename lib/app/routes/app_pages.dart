// ignore_for_file: constant_identifier_names

import 'package:flutter/material.dart';

import '../../modules/auth/views/forgot_password_screen.dart';
import '../../modules/auth/views/login_screen.dart';
import '../../modules/auth/views/otp_verification_screen.dart';
import '../../modules/auth/views/register_screen.dart';
import '../../modules/auth/views/reset_password_screen.dart';
import '../../modules/groups/views/group_details_screen.dart';
import '../../modules/groups/views/groups_screen.dart';
import '../../modules/home/views/home_screen.dart';
import '../../modules/splash/landing_screen.dart';
import '../../modules/splash/splash_screen.dart';
import 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.SPLASH;

  static final Map<String, WidgetBuilder> routes = {
    Routes.LANDING: (_) => const LandingScreen(),
    Routes.SPLASH: (_) => SplashScreen(),

    Routes.LOGIN: (_) => LoginScreen(),
    Routes.REGISTER: (_) => RegisterScreen(),

    Routes.FORGOT_PASSWORD: (_) => ForgotPasswordScreen(),
    Routes.OTP_VERIFICATION: (context) {
      final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
      return OtpVerificationScreen(email: email);
    },
    Routes.RESET_PASSWORD: (context) {
      final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
      return ResetPasswordScreen(email: email);
    },

    Routes.HOME: (_) => HomeScreen(),
    Routes.GROUPS: (_) => const GroupsScreen(),
    Routes.GROUP_DETAILS: (context) {
      final groupId =
          ModalRoute.of(context)?.settings.arguments as String? ?? '';
      return GroupDetailsScreen(groupId: groupId);
    },
  };
}
