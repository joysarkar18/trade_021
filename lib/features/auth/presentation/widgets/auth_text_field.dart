import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'auth_scaffold.dart';

/// Shared text field for auth forms, styled via the centralized theme.
class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final EdgeInsets scrollPadding;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.scrollPadding = const EdgeInsets.all(16),
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      scrollPadding: scrollPadding,
      validator: validator,
      onChanged: (value) {
        AuthScaffold.ensureActionVisible(context);
        onChanged?.call(value);
      },
      onFieldSubmitted: onFieldSubmitted,
      style: context.textStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, size: 20),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
