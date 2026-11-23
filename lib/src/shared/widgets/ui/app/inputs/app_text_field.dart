import '../../../../../imports/imports.dart';

/// Themed text field with Material / Cupertino chrome.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.errorText,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.prefixIcon,
    this.suffixIcon,
    this.initialValue,
    this.autofocus = false,
    this.pill = false,
    this.platform,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int? maxLines;
  final int? minLines;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? initialValue;
  final bool autofocus;
  final bool pill;
  final AppPlatformStyle? platform;

  @override
  Widget build(BuildContext context) {
    final useCupertino = context.resolveCupertinoUi(platform);
    final cs = context.colors;
    final hasError = errorText != null && errorText!.trim().isNotEmpty;

    if (useCupertino) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(label!, style: context.textTheme.labelLarge),
            SizedBox(height: AppSpacing.xs),
          ],
          CupertinoTextField(
            controller: controller,
            placeholder: hint,
            focusNode: focusNode,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            obscureText: obscureText,
            readOnly: readOnly,
            enabled: enabled,
            maxLines: maxLines,
            minLines: minLines,
            prefix: prefixIcon,
            suffix: suffixIcon,
            autofocus: autofocus,
            onChanged: onChanged,
            onSubmitted: onFieldSubmitted,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.ms,
            ),
            decoration: BoxDecoration(
              color: pill
                  ? cs.surfaceContainerLowest
                  : cs.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: pill ? AppBorders.full : AppBorders.input,
              border: pill
                  ? null
                  : Border.all(
                      color: hasError ? cs.error : cs.outlineVariant,
                    ),
            ),
          ),
          if (hasError)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                errorText!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: cs.error,
                  height: 1.3,
                ),
              ),
            ),
        ],
      );
    }

    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      validator: validator,
      style: context.textTheme.bodyLarge?.copyWith(color: cs.onSurface),
      cursorColor: cs.primary,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      readOnly: readOnly,
      enabled: enabled,
      maxLines: maxLines,
      minLines: minLines,
      autofocus: autofocus,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: cs.surfaceContainerLowest,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 15, 16, 15),
        labelStyle: context.textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        floatingLabelStyle: context.textTheme.labelMedium?.copyWith(
          color: cs.primary,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: context.textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        errorStyle: context.textTheme.bodySmall?.copyWith(
          color: cs.error,
          height: 1.3,
        ),
        errorMaxLines: 2,
        prefixIconColor: cs.onSurfaceVariant,
        suffixIconColor: cs.onSurfaceVariant,
        border: pill
            ? const OutlineInputBorder(
                borderRadius: AppBorders.full,
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: AppBorders.input,
                borderSide: BorderSide(color: cs.outlineVariant),
              ),
        enabledBorder: pill
            ? const OutlineInputBorder(
                borderRadius: AppBorders.full,
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: AppBorders.input,
                borderSide: BorderSide(color: cs.outlineVariant),
              ),
        disabledBorder: OutlineInputBorder(
          borderRadius: pill ? AppBorders.full : AppBorders.input,
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: pill ? AppBorders.full : AppBorders.input,
          borderSide: BorderSide(color: cs.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: pill ? AppBorders.full : AppBorders.input,
          borderSide: BorderSide(color: cs.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: pill ? AppBorders.full : AppBorders.input,
          borderSide: BorderSide(color: cs.error, width: 1.8),
        ),
      ),
    );
  }
}
