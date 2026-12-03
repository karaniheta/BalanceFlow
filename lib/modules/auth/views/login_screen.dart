import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/auth_toggle.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/custom_text_field.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../../../demo/demo_backend.dart';
import '../../../demo/demo_config.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(
    text: DemoConfig.enabled ? DemoBackend.defaultEmail : '',
  );
  final _passwordController = TextEditingController(
    text: DemoConfig.enabled ? DemoBackend.defaultPassword : '',
  );
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.HOME,
              (route) => false,
            );
          } else if (state is AuthFailure) {
            showSnackBar(context, state.error, isError: true);
          }
        },
        builder: (context, state) {
          return RetroBackdrop(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [ThemeToggleButton()],
                        ),
                        const SizedBox(height: 16),
                        RetroCard(
                          padding: const EdgeInsets.all(26),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const RetroStripeBar(height: 6),
                                const SizedBox(height: 20),
                                const Center(
                                  child: RetroIllustration(
                                    kind: RetroIllustrationKind.wallet,
                                    size: 98,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Welcome Back!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                    color: retro.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                CustomTextField(
                                  label: 'Email',
                                  controller: _emailController,
                                  prefixIcon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (val) => DemoConfig.enabled
                                      ? null
                                      : (val == null || val.isEmpty
                                          ? 'Email required'
                                          : null),
                                ),
                                CustomTextField(
                                  label: 'Password',
                                  controller: _passwordController,
                                  prefixIcon: Icons.lock_outline_rounded,
                                  obscureText: _obscurePassword,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: retro.textSecondary,
                                    ),
                                    onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                  validator: (val) => DemoConfig.enabled
                                      ? null
                                      : (val == null || val.isEmpty
                                          ? 'Password required'
                                          : null),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () => Navigator.pushNamed(
                                      context,
                                      Routes.FORGOT_PASSWORD,
                                    ),
                                    child: Text(
                                      'Forgot Password?',
                                      style: TextStyle(
                                        color: retro.coral,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                PrimaryButton(
                                  text: 'Login',
                                  icon: Icons.login_rounded,
                                  backgroundColor: retro.mustard,
                                  foregroundColor: retro.isDark
                                      ? retro.onAccent
                                      : retro.textPrimary,
                                  isLoading: state is AuthLoading,
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      context.read<AuthBloc>().add(
                                        LoginRequested(
                                          _emailController.text.trim(),
                                          _passwordController.text,
                                        ),
                                      );
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),
                                AuthToggle(
                                  text: "Don't have an account?",
                                  actionText: 'Register',
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    Routes.REGISTER,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
}
