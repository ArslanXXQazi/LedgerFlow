import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// A reusable text widget pairing Google Fonts cleanly across the app:
/// - Headings & Titles (`CustomText.heading`, `CustomText.title`, or `isHeading: true`):
///   **Plus Jakarta Sans** (refined SemiBold `w600`, soft slate color)
/// - Body, Subtitles, Captions & Labels:
///   **Inter** (clean Regular `w400` / Medium `w500`)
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
    this.isHeading = false,
  });

  const CustomText.heading(
    this.text, {
    super.key,
    this.fontSize = 24,
    this.fontWeight = FontWeight.w600,
    this.color = AppColors.textPrimary,
    this.height = 1.25,
    this.letterSpacing = -0.3,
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
  }) : isHeading = true;

  const CustomText.title(
    this.text, {
    super.key,
    this.fontSize = 18,
    this.fontWeight = FontWeight.w600,
    this.color = AppColors.textPrimary,
    this.height = 1.3,
    this.letterSpacing = -0.2,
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
  }) : isHeading = true;

  const CustomText.subtitle(
    this.text, {
    super.key,
    this.fontSize = 14.5,
    this.fontWeight = FontWeight.w400,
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
  }) : isHeading = false;

  const CustomText.body(
    this.text, {
    super.key,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w400,
    this.color = AppColors.textBody,
    this.height = 1.4,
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
  }) : isHeading = false;

  const CustomText.caption(
    this.text, {
    super.key,
    this.fontSize = 12,
    this.fontWeight = FontWeight.w400,
    this.color = AppColors.textSecondary,
    this.height = 1.35,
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
  }) : isHeading = false;

  final String text;
  final bool isHeading;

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
    final effectiveColor = color ??
        baseStyle.color ??
        (isHeading ? AppColors.textPrimary : AppColors.textBody);

    final merged = baseStyle.copyWith(
      fontSize: fontSize ?? baseStyle.fontSize,
      fontWeight: fontWeight ?? baseStyle.fontWeight,
      color: effectiveColor,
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

    final TextStyle resolvedStyle =
        (fontFamily != null || baseStyle.fontFamily != null)
            ? merged
            : (isHeading
                ? GoogleFonts.plusJakartaSans(textStyle: merged)
                : GoogleFonts.inter(textStyle: merged));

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
