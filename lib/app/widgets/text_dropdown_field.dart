import 'package:flutter/material.dart';

import '../theme/retro_theme.dart';

class CustomDropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final void Function(String?)? onChanged;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.items,
    this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final retro = context.retro;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        dropdownColor: retro.card,
        style: TextStyle(
          color: retro.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: retro.textSecondary,
            fontWeight: FontWeight.w700,
          ),
          filled: true,
          fillColor: retro.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: retro.border, width: 1.4),
          ),
        ),
      ),
    );
  }
}
