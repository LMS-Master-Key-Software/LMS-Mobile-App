import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';

/// Terminal screen for `403 ACCOUNT_SUSPENDED`.
///
/// The stored token is cleared before this screen is shown, so there is no
/// session left to return to — only signing in again or contacting support.
/// Back navigation is blocked on purpose.
class AccountSuspendedScreen extends StatelessWidget {
  const AccountSuspendedScreen({super.key, this.reason});

  /// The backend's own message. Shown verbatim when present, because it is
  /// the only place the candidate learns why the account was suspended.
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final detail = reason?.trim();
    return PopScope(
      canPop: false,
      child: MedicalScreen(
        title: 'status.account_suspended'.tr(),
        showAppBar: false,
        children: [
          MedicalEmpty(
            icon: Icons.gpp_bad_outlined,
            title: 'status.account_suspended'.tr(),
            message: detail == null || detail.isEmpty
                ? 'status.account_suspended_body'.tr()
                : detail,
          ),
          AppButton(
            key: const Key('account-suspended-support'),
            label: 'mvp.contact_support'.tr(),
            isFullWidth: true,
            onPressed: () => context.push(AppRoutes.contactSupport),
          ),
          AppButton(
            key: const Key('account-suspended-signin'),
            label: 'medical.sign_in'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.go(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}

/// Terminal screen for `409 DEVICE_RESET_REQUIRED`.
///
/// The account is bound to another installation. Only the backend can release
/// that binding, so the single action here is reaching support.
class DeviceLimitScreen extends StatelessWidget {
  const DeviceLimitScreen({super.key, this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) {
    final detail = reason?.trim();
    return PopScope(
      canPop: false,
      child: MedicalScreen(
        title: 'status.device_limit'.tr(),
        showAppBar: false,
        children: [
          MedicalEmpty(
            icon: Icons.devices_other_outlined,
            title: 'status.device_limit'.tr(),
            message: detail == null || detail.isEmpty
                ? 'status.device_limit_body'.tr()
                : detail,
          ),
          AppButton(
            key: const Key('device-limit-support'),
            label: 'mvp.contact_support'.tr(),
            isFullWidth: true,
            onPressed: () => context.push(AppRoutes.contactSupport),
          ),
          AppButton(
            key: const Key('device-limit-signin'),
            label: 'medical.sign_in'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.go(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
