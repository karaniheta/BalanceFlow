import 'package:flutter/material.dart';

import '../theme/retro_theme.dart';

class AuthToggle extends StatelessWidget {
  final String text;
  final String actionText;
  final VoidCallback onTap;

  const AuthToggle({
    super.key,
    required this.text,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: retro.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(
            actionText,
            style: TextStyle(
              color: retro.teal,
              fontWeight: FontWeight.w900,
              decoration: TextDecoration.underline,
              decorationColor: retro.teal,
            ),
          ),
        ),
      ],
    );
  }
}
