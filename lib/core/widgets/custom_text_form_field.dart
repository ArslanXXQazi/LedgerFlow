import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import 'custom_text.dart';

/// A reusable [TextFormField] wrapper with an optional external header label,
/// consistent borders/theme defaults, and full parameter customization.
class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.headerLabel,
    this.headerLabelStyle,
    this.headerLabelSpacing = 8,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.counterText,
    this.prefixText,
    this.suffixText,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.icon,
    this.prefixIconColor,
    this.suffixIconColor,
    this.prefixIconConstraints,
    this.suffixIconConstraints,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.expands = false,
    this.showCursor,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.autofillHints,
    this.autovalidateMode,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onSaved,
    this.onTap,
    this.onTapOutside,
    this.onEditingComplete,
    this.style,
    this.labelStyle,
    this.floatingLabelStyle,
    this.hintStyle,
    this.helperStyle,
    this.errorStyle,
    this.errorMaxLines,
    this.helperMaxLines,
    this.fillColor = AppColors.surface,
    this.filled = true,
    this.isDense = false,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 16,
    ),
    this.borderRadius = 12,
    this.borderWidth = 1,
    this.focusedBorderWidth = 1.5,
    this.borderColor = AppColors.border,
    this.enabledBorderColor,
    this.focusedBorderColor = AppColors.primary,
    this.errorBorderColor = AppColors.error,
    this.disabledBorderColor,
    this.cursorColor = AppColors.primary,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.disabledBorder,
    this.floatingLabelBehavior,
    this.alignLabelWithHint = false,
    this.decoration,
  })  : assert(
          initialValue == null || controller == null,
          'Cannot provide both initialValue and controller.',
        ),
        assert(
          !obscureText || maxLines == 1,
          'Obscured fields cannot be multiline.',
        );

  // Core & value
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;

  // Optional label shown above the field
  final String? headerLabel;
  final TextStyle? headerLabelStyle;
  final double headerLabelSpacing;

  // Decoration texts
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final String? counterText;
  final String? prefixText;
  final String? suffixText;

  // Icons & inline widgets
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final Widget? icon;
  final Color? prefixIconColor;
  final Color? suffixIconColor;
  final BoxConstraints? prefixIconConstraints;
  final BoxConstraints? suffixIconConstraints;

  // Input behavior
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final String obscuringCharacter;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool expands;
  final bool? showCursor;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final AutovalidateMode? autovalidateMode;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;

  // Validation & callbacks
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldSetter<String>? onSaved;
  final VoidCallback? onTap;
  final TapRegionCallback? onTapOutside;
  final VoidCallback? onEditingComplete;

  // Typography & decoration styling
  final TextStyle? style;
  final TextStyle? labelStyle;
  final TextStyle? floatingLabelStyle;
  final TextStyle? hintStyle;
  final TextStyle? helperStyle;
  final TextStyle? errorStyle;
  final int? errorMaxLines;
  final int? helperMaxLines;
  final Color? fillColor;
  final bool filled;
  final bool isDense;
  final EdgeInsetsGeometry? contentPadding;
  final double borderRadius;
  final double borderWidth;
  final double focusedBorderWidth;
  final Color? borderColor;
  final Color? enabledBorderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final Color? disabledBorderColor;
  final Color? cursorColor;
  final InputBorder? border;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final InputBorder? errorBorder;
  final InputBorder? focusedErrorBorder;
  final InputBorder? disabledBorder;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final bool alignLabelWithHint;
  final InputDecoration? decoration;

  OutlineInputBorder _buildOutlineBorder(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultColor = borderColor ?? AppColors.border;
    final focusedColor = focusedBorderColor ?? AppColors.primary;
    final errColor = errorBorderColor ?? AppColors.error;
    final disabledColor =
        disabledBorderColor ?? AppColors.border.withValues(alpha: 0.6);

    final resolvedDecoration = decoration ??
        InputDecoration(
          labelText: labelText,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          counterText: counterText,
          prefixText: prefixText,
          suffixText: suffixText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefix: prefix,
          suffix: suffix,
          icon: icon,
          prefixIconColor: prefixIconColor,
          suffixIconColor: suffixIconColor,
          prefixIconConstraints: prefixIconConstraints,
          suffixIconConstraints: suffixIconConstraints,
          labelStyle: labelStyle,
          floatingLabelStyle: floatingLabelStyle,
          hintStyle: hintStyle ??
              const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
          helperStyle: helperStyle,
          errorStyle: errorStyle,
          errorMaxLines: errorMaxLines,
          helperMaxLines: helperMaxLines,
          filled: filled,
          fillColor: fillColor,
          isDense: isDense,
          contentPadding: contentPadding,
          floatingLabelBehavior: floatingLabelBehavior,
          alignLabelWithHint: alignLabelWithHint,
          border: border ?? _buildOutlineBorder(defaultColor, borderWidth),
          enabledBorder: enabledBorder ??
              _buildOutlineBorder(
                enabledBorderColor ?? defaultColor,
                borderWidth,
              ),
          focusedBorder: focusedBorder ??
              _buildOutlineBorder(focusedColor, focusedBorderWidth),
          errorBorder:
              errorBorder ?? _buildOutlineBorder(errColor, borderWidth),
          focusedErrorBorder: focusedErrorBorder ??
              _buildOutlineBorder(errColor, focusedBorderWidth),
          disabledBorder: disabledBorder ??
              _buildOutlineBorder(disabledColor, borderWidth),
        );

    final field = TextFormField(
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      obscuringCharacter: obscuringCharacter,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      expands: expands,
      showCursor: showCursor,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      autovalidateMode: autovalidateMode,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      style: style ??
          const TextStyle(
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
      cursorColor: cursorColor,
      decoration: resolvedDecoration,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      onSaved: onSaved,
      onTap: onTap,
      onTapOutside: onTapOutside,
      onEditingComplete: onEditingComplete,
    );

    if (headerLabel == null || headerLabel!.isEmpty) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomText(
          headerLabel!,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          style: headerLabelStyle,
        ),
        SizedBox(height: headerLabelSpacing),
        field,
      ],
    );
  }
}
