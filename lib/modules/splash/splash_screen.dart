import 'package:flutter/material.dart';

import '../../../api.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';
import '../../../demo/demo_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _checkAuth();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(
      Duration(milliseconds: DemoConfig.enabled ? 850 : 2000),
    );
    final token = await Api.getToken();
    if (!mounted) return;
    if (token != null && token.isNotEmpty) {
      Navigator.pushReplacementNamed(context, Routes.HOME);
    } else {
      Navigator.pushReplacementNamed(context, Routes.LOGIN);
    }
  }

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Scaffold(
      body: RetroBackdrop(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: RetroCard(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 34),
              color: retro.card,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const RetroStripeBar(height: 7),
                    const SizedBox(height: 24),
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.96, end: 1.03).animate(
                        CurvedAnimation(
                          parent: _pulseController,
                          curve: Curves.easeInOut,
                        ),
                      ),
                      child: const RetroIllustration(
                        kind: RetroIllustrationKind.wallet,
                        size: 120,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'BalanceFlow',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                        color: retro.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RetroPillBadge(
                      label: 'SHARED EXPENSE LEDGER',
                      backgroundColor: retro.mustardSoft,
                      foregroundColor: retro.textPrimary,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: 140,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 7,
                          backgroundColor: retro.cardElevated,
                          color: retro.teal,
                        ),
                      ),
                    ),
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
