import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/app_bar.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/custom_text_field.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../../../demo/demo_config.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;

  const OtpVerificationScreen({super.key, required this.email});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController(
    text: DemoConfig.enabled ? '199490' : '',
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Scaffold(
      appBar: const CustomAppBar(title: 'Verify OTP'),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthOtpVerified) {
            Navigator.pushReplacementNamed(
              context,
              Routes.RESET_PASSWORD,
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
                              kind: RetroIllustrationKind.activities,
                              size: 92,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Check Your Inbox',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: retro.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Enter the OTP sent to ${widget.email}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: retro.textSecondary,
                              fontSize: 14.5,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 22),
                          CustomTextField(
                            label: 'OTP Code',
                            controller: _otpController,
                            prefixIcon: Icons.pin_outlined,
                            keyboardType: TextInputType.number,
                            validator: (val) => DemoConfig.enabled
                                ? null
                                : (val == null || val.isEmpty
                                    ? 'OTP required'
                                    : null),
                          ),
                          const SizedBox(height: 22),
                          PrimaryButton(
                            text: 'Verify OTP',
                            icon: Icons.verified_outlined,
                            backgroundColor: retro.mustard,
                            foregroundColor: retro.isDark
                                ? retro.onAccent
                                : retro.textPrimary,
                            isLoading: state is AuthLoading,
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                context.read<AuthBloc>().add(
                                  VerifyOtpRequested(
                                    widget.email,
                                    _otpController.text.trim(),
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
