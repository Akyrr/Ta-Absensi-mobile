import 'package:flutter/material.dart';

import '../constants/app_color.dart';

class AppInputLabel extends StatelessWidget {
  final String text;
  final bool requiredField;

  const AppInputLabel(
    this.text, {
    super.key,
    this.requiredField = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          children: requiredField
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.statusAlpha),
                  ),
                ]
              : const [],
        ),
      ),
    );
  }
}

class AppInputDecoration {
  static InputDecoration standard({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: AppColors.textTertiary,
      ),
      filled: true,
      fillColor: AppColors.backgroundSecondary,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: border(AppColors.borderPrimary),
      enabledBorder: border(AppColors.borderPrimary),
      focusedBorder: border(AppColors.borderStrong, 1.4),
      errorBorder: border(AppColors.statusAlpha),
      focusedErrorBorder: border(AppColors.statusAlpha, 1.4),
    );
  }
}
