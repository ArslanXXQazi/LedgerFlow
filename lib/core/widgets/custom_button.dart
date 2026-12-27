import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'custom_text.dart';

enum CustomButtonVariant { elevated, outlined, text }

/// A reusable button widget supporting elevated, outlined, and text variants,
/// loading/disabled states, optional leading/trailing icons, and full styling.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    this.text,
    this.child,
    this.onPressed,
    this.onLongPress,
    this.prefixIcon,
    this.suffixIcon,
    this.iconSpacing = 8,
    this.isLoading = false,
    this.isDisabled = false,
    this.loaderColor,
    this.loaderSize = 22,
    this.loaderStrokeWidth = 2.2,
    this.loadingWidget,
    this.isFullWidth = true,
    this.width,
    this.height = 52,
    this.padding,
    this.margin,
    this.contentAlignment = MainAxisAlignment.center,
    this.variant = CustomButtonVariant.elevated,
    this.backgroundColor,
    this.disabledBackgroundColor,
    this.foregroundColor,
    this.disabledForegroundColor,
    this.overlayColor,
    this.shadowColor,
    this.surfaceTintColor,
    this.borderColor,
    this.borderWidth = 1.2,
    this.borderRadius = 12,
    this.shape,
    this.elevation,
    this.textStyle,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w500,
    this.letterSpacing,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
  }) : assert(
          text != null || child != null,
          'Either text or child must be provided.',
        );

  const CustomButton.outlined({
    super.key,
    this.text,
    this.child,
    this.onPressed,
    this.onLongPress,
    this.prefixIcon,
    this.suffixIcon,
    this.iconSpacing = 8,
    this.isLoading = false,
    this.isDisabled = false,
    this.loaderColor,
    this.loaderSize = 22,
    this.loaderStrokeWidth = 2.2,
    this.loadingWidget,
    this.isFullWidth = true,
    this.width,
    this.height = 52,
    this.padding,
    this.margin,
    this.contentAlignment = MainAxisAlignment.center,
    this.backgroundColor,
    this.disabledBackgroundColor,
    this.foregroundColor = AppColors.primary,
    this.disabledForegroundColor,
    this.overlayColor,
    this.shadowColor,
    this.surfaceTintColor,
    this.borderColor = AppColors.primary,
    this.borderWidth = 1.2,
    this.borderRadius = 12,
    this.shape,
    this.elevation = 0,
    this.textStyle,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w500,
    this.letterSpacing,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
  })  : variant = CustomButtonVariant.outlined,
        assert(
          text != null || child != null,
          'Either text or child must be provided.',
        );

  const CustomButton.text({
    super.key,
    this.text,
    this.child,
    this.onPressed,
    this.onLongPress,
    this.prefixIcon,
    this.suffixIcon,
    this.iconSpacing = 6,
    this.isLoading = false,
    this.isDisabled = false,
    this.loaderColor,
    this.loaderSize = 18,
    this.loaderStrokeWidth = 2,
    this.loadingWidget,
    this.isFullWidth = false,
    this.width,
    this.height = 40,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.margin,
    this.contentAlignment = MainAxisAlignment.center,
    this.backgroundColor,
    this.disabledBackgroundColor,
    this.foregroundColor = AppColors.primary,
    this.disabledForegroundColor,
    this.overlayColor,
    this.shadowColor,
    this.surfaceTintColor,
    this.borderColor,
    this.borderWidth = 0,
    this.borderRadius = 8,
    this.shape,
    this.elevation = 0,
    this.textStyle,
    this.fontSize = 13.5,
    this.fontWeight = FontWeight.w500,
    this.letterSpacing,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
  })  : variant = CustomButtonVariant.text,
        assert(
          text != null || child != null,
          'Either text or child must be provided.',
        );

  // Content & actions
  final String? text;
  final Widget? child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final double iconSpacing;

  // State
  final bool isLoading;
  final bool isDisabled;
  final Color? loaderColor;
  final double loaderSize;
  final double loaderStrokeWidth;
  final Widget? loadingWidget;

  // Layout
  final bool isFullWidth;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final MainAxisAlignment contentAlignment;

  // Appearance
  final CustomButtonVariant variant;
  final Color? backgroundColor;
  final Color? disabledBackgroundColor;
  final Color? foregroundColor;
  final Color? disabledForegroundColor;
  final Color? overlayColor;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final OutlinedBorder? shape;
  final double? elevation;
  final TextStyle? textStyle;
  final double? fontSize;
  final FontWeight? fontWeight;
  final double? letterSpacing;

  // Accessibility & focus
  final FocusNode? focusNode;
  final bool autofocus;
  final Clip clipBehavior;

  Color get _resolvedForeground {
    if (foregroundColor != null) return foregroundColor!;
    return switch (variant) {
      CustomButtonVariant.elevated => Colors.white,
      CustomButtonVariant.outlined => AppColors.primary,
      CustomButtonVariant.text => AppColors.primary,
    };
  }

  Widget _buildContent(Color effectiveForeground) {
    if (isLoading) {
      return loadingWidget ??
          SizedBox(
            width: loaderSize,
            height: loaderSize,
            child: CircularProgressIndicator(
              strokeWidth: loaderStrokeWidth,
              color: loaderColor ?? effectiveForeground,
            ),
          );
    }

    final baseTextStyle = textStyle ?? const TextStyle();
    final mainChild = child ??
        CustomText(
          text!,
          style: baseTextStyle,
          fontSize: fontSize ?? baseTextStyle.fontSize,
          fontWeight: fontWeight ?? baseTextStyle.fontWeight,
          letterSpacing: letterSpacing ?? baseTextStyle.letterSpacing,
          color: baseTextStyle.color ?? effectiveForeground,
        );

    if (prefixIcon == null && suffixIcon == null) {
      return mainChild;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: contentAlignment,
      children: [
        if (prefixIcon != null) ...[
          prefixIcon!,
          SizedBox(width: iconSpacing),
        ],
        Flexible(child: mainChild),
        if (suffixIcon != null) ...[
          SizedBox(width: iconSpacing),
          suffixIcon!,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canPress = !isLoading && !isDisabled && onPressed != null;
    final VoidCallback? effectiveOnPressed = canPress ? onPressed : null;
    final VoidCallback? effectiveOnLongPress = canPress ? onLongPress : null;

    final effectiveShape = shape ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        );
    final effectiveForeground = _resolvedForeground;
    final effectiveSize =
        Size(isFullWidth ? double.infinity : (width ?? 0), height);
    final content = _buildContent(
      effectiveOnPressed == null && disabledForegroundColor != null
          ? disabledForegroundColor!
          : effectiveForeground,
    );

    final ButtonStyle style;
    final Widget button;

    switch (variant) {
      case CustomButtonVariant.elevated:
        style = ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          disabledBackgroundColor: disabledBackgroundColor,
          foregroundColor: effectiveForeground,
          disabledForegroundColor: disabledForegroundColor,
          overlayColor: overlayColor,
          shadowColor: shadowColor,
          surfaceTintColor: surfaceTintColor,
          elevation: elevation,
          minimumSize: effectiveSize,
          padding: padding,
          shape: effectiveShape,
          side: borderColor != null
              ? BorderSide(color: borderColor!, width: borderWidth)
              : null,
        );
        button = ElevatedButton(
          onPressed: effectiveOnPressed,
          onLongPress: effectiveOnLongPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: content,
        );
      case CustomButtonVariant.outlined:
        style = OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          disabledBackgroundColor: disabledBackgroundColor,
          foregroundColor: effectiveForeground,
          disabledForegroundColor: disabledForegroundColor,
          overlayColor: overlayColor,
          shadowColor: shadowColor,
          surfaceTintColor: surfaceTintColor,
          elevation: elevation,
          minimumSize: effectiveSize,
          padding: padding,
          shape: effectiveShape,
          side: BorderSide(
            color: borderColor ?? AppColors.primary,
            width: borderWidth,
          ),
        );
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          onLongPress: effectiveOnLongPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: content,
        );
      case CustomButtonVariant.text:
        style = TextButton.styleFrom(
          backgroundColor: backgroundColor,
          disabledBackgroundColor: disabledBackgroundColor,
          foregroundColor: effectiveForeground,
          disabledForegroundColor: disabledForegroundColor,
          overlayColor: overlayColor,
          shadowColor: shadowColor,
          surfaceTintColor: surfaceTintColor,
          elevation: elevation,
          minimumSize: effectiveSize,
          padding: padding,
          shape: effectiveShape,
        );
        button = TextButton(
          onPressed: effectiveOnPressed,
          onLongPress: effectiveOnLongPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: content,
        );
    }

    Widget result = button;
    if (width != null) {
      result = SizedBox(width: width, height: height, child: result);
    } else if (isFullWidth) {
      result = SizedBox(width: double.infinity, height: height, child: result);
    }

    if (margin != null) {
      result = Padding(padding: margin!, child: result);
    }

    return result;
  }
}
