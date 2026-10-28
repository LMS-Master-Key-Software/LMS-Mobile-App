import 'package:cources/src/imports/core_imports.dart';

/// Shared validation for every credential form.
///
/// Keep this policy aligned with the backend. The backend remains authoritative.
abstract final class AuthValidators {
  static const int minimumPasswordLength = 8;

  static String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'auth.name_required'.tr();
    if (name.length < 2) return 'auth.name_too_short'.tr();
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'auth.email_required'.tr();
    if (!AppUtils.isValidEmail(email)) return 'auth.email_invalid'.tr();
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'auth.password_required'.tr();
    return null;
  }

  static String? newPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'auth.password_required'.tr();
    if (password.length < minimumPasswordLength) {
      return 'auth.password_too_short'.tr();
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      return 'auth.password_weak'.tr();
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'auth.confirm_password_required'.tr();
    }
    if (value != original) return 'auth.passwords_do_not_match'.tr();
    return null;
  }

  static String? verificationCode(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) return 'auth.code_required'.tr();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      return 'auth.code_invalid_format'.tr();
    }
    return null;
  }

  static String? resetToken(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'auth.invalid_reset_link'.tr();
    }
    return null;
  }
}
