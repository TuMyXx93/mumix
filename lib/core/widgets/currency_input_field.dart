import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared numeric input field using [TextField] and an accessible clear button.
class CurrencyInputField extends StatelessWidget {
  const CurrencyInputField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    required this.onChanged,
    required this.onClear,
    this.hintText,
    this.inputFormatters,
    this.errorText,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String labelText;
  final IconData prefixIcon;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String? hintText;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        errorText: errorText,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: IconButton(
          tooltip: 'Limpiar campo',
          icon: const Icon(Icons.close_rounded, size: 18),
          onPressed: () {
            controller.clear();
            onClear();
          },
        ),
      ),
    );
  }
}
