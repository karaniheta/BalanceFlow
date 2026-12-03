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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController(
    text: DemoConfig.enabled ? DemoBackend.defaultEmail : '',
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Scaffold(
      appBar: const CustomAppBar(title: 'Forgot Password'),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthOtpSent) {
            Navigator.pushReplacementNamed(
              context,
              Routes.OTP_VERIFICATION,
              arguments: state.email,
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
                              kind: RetroIllustrationKind.notifications,
                              size: 92,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Reset Your Key',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: retro.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Enter your email address and we will send a verification OTP.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: retro.textSecondary,
                              fontSize: 14.5,
                              height: 1.4,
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
                          const SizedBox(height: 22),
                          PrimaryButton(
                            text: 'Send OTP',
                            icon: Icons.send_rounded,
                            isLoading: state is AuthLoading,
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                context.read<AuthBloc>().add(
                                  ForgotPasswordRequested(
                                    _emailController.text.trim(),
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
