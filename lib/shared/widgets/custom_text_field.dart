import 'package:flutter/material.dart';

/// Reusable text field component with built-in styling for the Mini SaaS app.
class CustomTextField extends StatelessWidget {
  const CustomTextField({
    required this.controller,
    required this.labelText,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.prefixIcon,
    super.key,
  });

  /// Controls the text being edited.
  final TextEditingController controller;

  /// The text to display as the label/placeholder.
  final String labelText;

  /// Optional validator function.
  final String? Function(String?)? validator;

  /// Whether the text should be obscured (e.g. for passwords).
  final bool obscureText;

  /// Type of keyboard to display.
  final TextInputType? keyboardType;

  /// Action expected from the keyboard (next, done, etc).
  final TextInputAction? textInputAction;

  /// Optional prefix icon.
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: validator,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
    );
  }
}
