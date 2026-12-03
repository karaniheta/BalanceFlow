import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/app_bar.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/custom_text_field.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../../../demo/demo_backend.dart';
import '../../../demo/demo_config.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordController = TextEditingController(
    text: DemoConfig.enabled ? DemoBackend.defaultPassword : '',
  );
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Scaffold(
      appBar: const CustomAppBar(title: 'Reset Password'),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            showSnackBar(context, state.message);
            Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.LOGIN,
              (route) => false,
            );
          } else if (state is AuthFailure) {
            showSnackBar(context, state.error, isError: true);
          }
        },
        builder: (context, state) {
          return RetroBackdrop(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: RetroCard(
                    padding: const EdgeInsets.all(26),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const RetroStripeBar(height: 6),
                          const SizedBox(height: 20),
                          const Center(
                            child: RetroIllustration(
                              kind: RetroIllustrationKind.wallet,
                              size: 92,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Set New Password',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: retro.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Create a fresh password for ${widget.email}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: retro.textSecondary,
                              fontSize: 14.5,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 22),
                          CustomTextField(
                            label: 'New Password',
                            controller: _passwordController,
                            prefixIcon: Icons.lock_reset_rounded,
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
                          const SizedBox(height: 22),
                          PrimaryButton(
                            text: 'Reset Password',
                            icon: Icons.check_circle_outline_rounded,
                            isLoading: state is AuthLoading,
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                context.read<AuthBloc>().add(
                                  ResetPasswordRequested(
                                    widget.email,
                                    _passwordController.text,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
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
