import 'package:flutter/material.dart';
import '../core/constants/app_text_styles.dart';

enum TextType {
  displayLarge,
  headingLarge,
  headingMedium,
  headingSmall,
  bodyLarge,
  bodyMedium,
  bodySmall,
  caption,
  label,
}

class AppText extends StatelessWidget {
  final String text;
  final TextType type;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const AppText(
    this.text, {
    super.key,
    this.type = TextType.bodyMedium,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    TextStyle style = _getStyle(context);
    if (color != null) style = style.copyWith(color: color);
    return Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  TextStyle _getStyle(BuildContext context) {
    switch (type) {
      case TextType.displayLarge:
        return AppTextStyles.displayLarge(context);
      case TextType.headingLarge:
        return AppTextStyles.headingLarge(context);
      case TextType.headingMedium:
        return AppTextStyles.headingMedium(context);
      case TextType.headingSmall:
        return AppTextStyles.headingSmall(context);
      case TextType.bodyLarge:
        return AppTextStyles.bodyLarge(context);
      case TextType.bodyMedium:
        return AppTextStyles.bodyMedium(context);
      case TextType.bodySmall:
        return AppTextStyles.bodySmall(context);
      case TextType.caption:
        return AppTextStyles.caption(context);
      case TextType.label:
        return AppTextStyles.labelText(context);
    }
  }
}