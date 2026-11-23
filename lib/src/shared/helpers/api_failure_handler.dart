import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';

import '../../routing/app_routes.dart';
import '../../services/auth_token_store.dart';
import '../../services/session_expiry_service.dart';
import '../../utils/failure.dart';
import 'show_toast.dart';

/// How a failure should be presented, decided once for the whole app.
enum ApiFailurePresentation {
  /// A dedicated destination was pushed; the caller must not render anything.
  navigated,

  /// A toast was shown; the caller keeps its current content on screen.
  toast,

  /// The caller owns the presentation — render [ApiFailureView] inline.
  inline,
}

/// Routes a failure to its required destination.
///
/// This is the counterpart of `ApiErrorMapper`: the mapper decides *what* the
/// failure is, this decides *where the candidate goes*. Screens call it before
/// rendering an inline error, so a suspended account or an expired session can
/// never be flattened into a generic "something went wrong" toast.
///
/// Returns how the failure was handled. Only [ApiFailurePresentation.inline]
/// leaves the caller responsible for showing something.
ApiFailurePresentation handleApiFailure(
  BuildContext context,
  Failure failure, {
  AuthTokenStorage? tokenStore,
  SessionExpiryService? sessionExpiry,
}) {
  final message = failure.message.trim();

  switch (failure) {
    // 403 ACCOUNT_SUSPENDED — terminal. Drop the token, then leave the stack.
    case AccountSuspendedFailure():
      (tokenStore ?? AuthTokenStore.instance).clear();
      context.go(
        Uri(
          path: AppRoutes.accountSuspended,
          queryParameters: message.isEmpty ? null : {'reason': message},
        ).toString(),
      );
      return ApiFailurePresentation.navigated;

    // 409 DEVICE_RESET_REQUIRED — terminal until support releases the binding.
    case DeviceResetRequiredFailure():
      context.go(
        Uri(
          path: AppRoutes.deviceLimit,
          queryParameters: message.isEmpty ? null : {'reason': message},
        ).toString(),
      );
      return ApiFailurePresentation.navigated;

    // 403 PASSWORD_CHANGE_REQUIRED — forced to S009, no way back.
    case PasswordChangeRequiredFailure():
      context.go(AppRoutes.changePassword);
      return ApiFailurePresentation.navigated;

    // 401 UNAUTHENTICATED — clear the session once, then S039.
    case UnauthorizedFailure():
      (sessionExpiry ?? SessionExpiryService.instance).notifyExpired();
      context.go(
        RouteAccessRedirect.authRequired(
          GoRouterState.of(context).uri.toString(),
        ),
      );
      return ApiFailurePresentation.navigated;

    // 409 LEVEL_NOT_AVAILABLE — transient; the candidate stays where they are.
    case LevelNotAvailableFailure():
      showGlobalToast(
        message: message.isEmpty ? 'level.notAvailable'.tr() : message,
        status: 'error',
      );
      return ApiFailurePresentation.toast;

    default:
      return ApiFailurePresentation.inline;
  }
}

/// Builds the `/auth-required` location without importing the router barrel.
abstract final class RouteAccessRedirect {
  static String authRequired(String from) => Uri(
        path: AppRoutes.authRequired,
        queryParameters: {
          if (from.isNotEmpty && from.startsWith('/') && !from.startsWith('//'))
            'from': from,
          'expired': '1',
        },
      ).toString();
}

/// Localized copy for a failure that is rendered rather than navigated to.
///
/// Prefers the backend's own message, because the whole point of the error
/// contract is that the server explains what the candidate should do.
({IconData icon, String title, String message}) apiFailureCopy(
  Failure failure,
) {
  final serverMessage = failure.message.trim();
  final (icon, titleKey, fallbackKey) = switch (failure) {
    LevelAccessDeniedFailure() => (
        Icons.lock_outline,
        'level.accessDenied',
        'level.accessDeniedBody',
      ),
    ContentNotAvailableFailure() => (
        Icons.folder_off_outlined,
        'content.unavailable',
        'content.unavailableBody',
      ),
    AssessmentNotAvailableFailure() => (
        Icons.quiz_outlined,
        'assessment.notAvailable',
        'assessment.notAvailableBody',
      ),
    LevelNotAvailableFailure() => (
        Icons.layers_clear_outlined,
        'level.notAvailable',
        'level.notAvailableBody',
      ),
    AccountSuspendedFailure() => (
        Icons.gpp_bad_outlined,
        'status.account_suspended',
        'status.account_suspended_body',
      ),
    DeviceResetRequiredFailure() => (
        Icons.devices_other_outlined,
        'status.device_limit',
        'status.device_limit_body',
      ),
    ForbiddenFailure() => (
        Icons.lock_outline,
        'status.forbidden',
        'status.forbidden_body',
      ),
    NotFoundFailure() => (
        Icons.search_off_outlined,
        'status.not_found',
        'status.not_found_body',
      ),
    NetworkFailure() || TimeoutFailure() => (
        Icons.wifi_off_outlined,
        'status.offline',
        'status.offline_body',
      ),
    _ => (Icons.cloud_off_outlined, 'status.server', 'status.server_body'),
  };

  return (
    icon: icon,
    title: titleKey.tr(),
    message: serverMessage.isEmpty ? fallbackKey.tr() : serverMessage,
  );
}

/// Whether [failure] must take over the whole screen rather than appear as a
/// small inline error.
bool isFullScreenFailure(Failure failure) =>
    failure is LevelAccessDeniedFailure ||
    failure is ContentNotAvailableFailure ||
    failure is AssessmentNotAvailableFailure;
