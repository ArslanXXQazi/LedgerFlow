import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// A reusable text widget that keeps typography consistent across the app
/// while exposing all common [Text] and [TextStyle] parameters.
class CustomText extends StatelessWidget {
  const CustomText(
    this.text, {
    super.key,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.height,
    this.letterSpacing,
    this.wordSpacing,
    this.fontStyle,
    this.fontFamily,
    this.decoration,
    this.decorationColor,
    this.decorationStyle,
    this.decorationThickness,
    this.backgroundColor,
    this.shadows,
    this.style,
    this.textAlign,
    this.textDirection,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.textScaler,
    this.strutStyle,
    this.semanticsLabel,
    this.locale,
  });

  const CustomText.heading(
    this.text, {
    super.key,
    this.fontSize = 26,
    this.fontWeight = FontWeight.bold,
    this.color = AppColors.textPrimary,
    this.height,
    this.letterSpacing,
    this.wordSpacing,
    this.fontStyle,
    this.fontFamily,
    this.decoration,
    this.decorationColor,
    this.decorationStyle,
    this.decorationThickness,
    this.backgroundColor,
    this.shadows,
    this.style,
    this.textAlign,
    this.textDirection,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.textScaler,
    this.strutStyle,
    this.semanticsLabel,
    this.locale,
  });

  const CustomText.title(
    this.text, {
    super.key,
    this.fontSize = 20,
    this.fontWeight = FontWeight.w600,
    this.color = AppColors.textPrimary,
    this.height,
    this.letterSpacing,
    this.wordSpacing,
    this.fontStyle,
    this.fontFamily,
    this.decoration,
    this.decorationColor,
    this.decorationStyle,
    this.decorationThickness,
    this.backgroundColor,
    this.shadows,
    this.style,
    this.textAlign,
    this.textDirection,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.textScaler,
    this.strutStyle,
    this.semanticsLabel,
    this.locale,
  });

  const CustomText.subtitle(
    this.text, {
    super.key,
    this.fontSize = 15,
    this.fontWeight = FontWeight.normal,
    this.color = AppColors.textSecondary,
    this.height = 1.5,
    this.letterSpacing,
    this.wordSpacing,
    this.fontStyle,
    this.fontFamily,
    this.decoration,
    this.decorationColor,
    this.decorationStyle,
    this.decorationThickness,
    this.backgroundColor,
    this.shadows,
    this.style,
    this.textAlign,
    this.textDirection,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.textScaler,
    this.strutStyle,
    this.semanticsLabel,
    this.locale,
  });

  const CustomText.body(
    this.text, {
    super.key,
    this.fontSize = 14,
    this.fontWeight = FontWeight.normal,
    this.color = AppColors.textPrimary,
    this.height,
    this.letterSpacing,
    this.wordSpacing,
    this.fontStyle,
    this.fontFamily,
    this.decoration,
    this.decorationColor,
    this.decorationStyle,
    this.decorationThickness,
    this.backgroundColor,
    this.shadows,
    this.style,
    this.textAlign,
    this.textDirection,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.textScaler,
    this.strutStyle,
    this.semanticsLabel,
    this.locale,
  });

  const CustomText.caption(
    this.text, {
    super.key,
    this.fontSize = 12,
    this.fontWeight = FontWeight.normal,
    this.color = AppColors.textSecondary,
    this.height,
    this.letterSpacing,
    this.wordSpacing,
    this.fontStyle,
    this.fontFamily,
    this.decoration,
    this.decorationColor,
    this.decorationStyle,
    this.decorationThickness,
    this.backgroundColor,
    this.shadows,
    this.style,
    this.textAlign,
    this.textDirection,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.textScaler,
    this.strutStyle,
    this.semanticsLabel,
    this.locale,
  });

  final String text;

  // TextStyle overrides
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final double? height;
  final double? letterSpacing;
  final double? wordSpacing;
  final FontStyle? fontStyle;
  final String? fontFamily;
  final TextDecoration? decoration;
  final Color? decorationColor;
  final TextDecorationStyle? decorationStyle;
  final double? decorationThickness;
  final Color? backgroundColor;
  final List<Shadow>? shadows;
  final TextStyle? style;

  // Text layout & behavior
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final TextOverflow? overflow;
  final int? maxLines;
  final bool? softWrap;
  final TextScaler? textScaler;
  final StrutStyle? strutStyle;
  final String? semanticsLabel;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? const TextStyle();
    final resolvedStyle = baseStyle.copyWith(
      fontSize: fontSize ?? baseStyle.fontSize,
      fontWeight: fontWeight ?? baseStyle.fontWeight,
      color: color ?? baseStyle.color ?? AppColors.textPrimary,
      height: height ?? baseStyle.height,
      letterSpacing: letterSpacing ?? baseStyle.letterSpacing,
      wordSpacing: wordSpacing ?? baseStyle.wordSpacing,
      fontStyle: fontStyle ?? baseStyle.fontStyle,
      fontFamily: fontFamily ?? baseStyle.fontFamily,
      decoration: decoration ?? baseStyle.decoration,
      decorationColor: decorationColor ?? baseStyle.decorationColor,
      decorationStyle: decorationStyle ?? baseStyle.decorationStyle,
      decorationThickness: decorationThickness ?? baseStyle.decorationThickness,
      backgroundColor: backgroundColor ?? baseStyle.backgroundColor,
      shadows: shadows ?? baseStyle.shadows,
    );

    return Text(
      text,
      style: resolvedStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      overflow: overflow,
      maxLines: maxLines,
      softWrap: softWrap,
      textScaler: textScaler,
      strutStyle: strutStyle,
      semanticsLabel: semanticsLabel,
      locale: locale,
    );
  }
}
