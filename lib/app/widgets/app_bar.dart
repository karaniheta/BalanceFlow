import 'package:flutter/material.dart';

import '../theme/retro_theme.dart';
import 'retro_surfaces.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showThemeToggle;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showThemeToggle = true,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          color: retro.textPrimary,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.3,
        ),
      ),
      backgroundColor: retro.cardElevated,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: retro.textPrimary),
      actions: [
        ...?actions,
        if (showThemeToggle) const ThemeToggleButton(),
        const SizedBox(width: 6),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: Container(height: 1.5, color: retro.border),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 2);
}
