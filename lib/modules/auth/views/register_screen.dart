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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fullNameController = TextEditingController(
    text: DemoConfig.enabled ? 'Heta Karani' : '',
  );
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
    _fullNameController.dispose();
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
            showSnackBar(context, state.message);
            Navigator.pushReplacementNamed(context, Routes.LOGIN);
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
                                    kind: RetroIllustrationKind.groups,
                                    size: 94,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Join the Crew',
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
                                  label: 'Full Name',
                                  controller: _fullNameController,
                                  prefixIcon: Icons.person_outline_rounded,
                                  validator: (val) => DemoConfig.enabled
                                      ? null
                                      : (val == null || val.isEmpty
                                          ? 'Name required'
                                          : null),
                                ),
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
                                const SizedBox(height: 20),
                                PrimaryButton(
                                  text: 'Create Account',
                                  icon: Icons.person_add_alt_1_rounded,
                                  backgroundColor: retro.mustard,
                                  foregroundColor: retro.isDark
                                      ? retro.onAccent
                                      : retro.textPrimary,
                                  isLoading: state is AuthLoading,
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      context.read<AuthBloc>().add(
                                        RegisterRequested(
                                          _fullNameController.text.trim(),
                                          _emailController.text.trim(),
                                          _passwordController.text,
                                        ),
                                      );
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),
                                AuthToggle(
                                  text: 'Already have an account?',
                                  actionText: 'Login',
                                  onTap: () => Navigator.pop(context),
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
