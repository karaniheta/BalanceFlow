import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/retro_theme.dart';
import '../../../app/widgets/common_widget.dart';
import '../../../app/widgets/retro_illustrations.dart';
import '../../../app/widgets/retro_surfaces.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  Future<void> _launchUrl() async {
    final Uri url = Uri.parse(
      'https://drive.google.com/file/d/1yO9MALncndCaV5Hd6G_cobhaoSKv2V2m/view?usp=drive_link',
    );
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Scaffold(
      body: RetroBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: RetroPillBadge(
                            label: 'EST. 90S EDITION',
                            icon: Icons.auto_awesome_rounded,
                            backgroundColor: retro.mustardSoft,
                            foregroundColor: retro.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const ThemeToggleButton(),
                      ],
                    ),
                    const SizedBox(height: 18),
                    RetroCard(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const RetroStripeBar(height: 7),
                          const SizedBox(height: 24),
                          const RetroIllustration(
                            kind: RetroIllustrationKind.wallet,
                            size: 128,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Welcome to\nBalanceFlow',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              height: 1.08,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.8,
                              color: retro.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Split bills, track group tabs, and settle up with zero drama — wrapped in warm vintage charm.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.45,
                              color: retro.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 28),
                          PrimaryButton(
                            text: 'Download App',
                            icon: Icons.download_rounded,
                            onPressed: _launchUrl,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Divider(color: retro.divider, thickness: 1.4),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  'OR',
                                  style: TextStyle(
                                    color: retro.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(color: retro.divider, thickness: 1.4),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  Routes.SPLASH,
                                );
                              },
                              icon: const Icon(Icons.public_rounded),
                              label: const Text('Continue on Website'),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: retro.cardElevated,
                                foregroundColor: retro.textPrimary,
                                side: BorderSide(color: retro.border, width: 1.6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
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
