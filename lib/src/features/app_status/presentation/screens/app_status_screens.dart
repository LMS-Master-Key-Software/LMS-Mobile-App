import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';

/// A reusable, navigable application state for failures outside a feature flow.
enum ApplicationIssue { offline, server, session, forbidden, maintenance }

class ApplicationStatusScreen extends StatelessWidget {
  const ApplicationStatusScreen({super.key, required this.issue});
  final ApplicationIssue issue;

  @override
  Widget build(BuildContext context) {
    final (icon, title, detail) = switch (issue) {
      ApplicationIssue.offline => (
          Icons.wifi_off_outlined,
          'status.offline',
          'status.offline_body'
        ),
      ApplicationIssue.server => (
          Icons.cloud_off_outlined,
          'status.server',
          'status.server_body'
        ),
      ApplicationIssue.session => (
          Icons.lock_clock_outlined,
          'status.session',
          'status.session_body'
        ),
      ApplicationIssue.forbidden => (
          Icons.lock_outline,
          'status.forbidden',
          'status.forbidden_body'
        ),
      ApplicationIssue.maintenance => (
          Icons.build_outlined,
          'status.maintenance',
          'status.maintenance_body'
        ),
    };
    return MedicalScreen(title: title.tr(), children: [
      MedicalEmpty(icon: icon, title: title.tr(), message: detail.tr()),
      AppButton(
        label: 'status.retry'.tr(),
        isFullWidth: true,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.home),
      ),
      if (issue == ApplicationIssue.session)
        AppButton(
          label: 'medical.sign_in'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.go(AppRoutes.login),
        ),
      if (issue == ApplicationIssue.forbidden ||
          issue == ApplicationIssue.maintenance)
        AppButton(
          label: 'mvp.contact_support'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.push(AppRoutes.contactSupport),
        ),
    ]);
  }
}

class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key, this.mandatory = false});
  final bool mandatory;

  @override
  Widget build(BuildContext context) {
    final title =
        mandatory ? 'status.update'.tr() : 'status.update_available'.tr();
    return MedicalScreen(
      title: title,
      children: [
        MedicalEmpty(
          icon: Icons.system_update_outlined,
          title: title,
          message: 'status.update_body'.tr(),
        ),
        MedicalPanel(child: Text('status.update_unavailable'.tr())),
        if (!mandatory)
          AppButton(
            label: 'status.retry'.tr(),
            isFullWidth: true,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.home),
          ),
        if (!mandatory)
          AppButton(
            label: 'status.later'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.go(AppRoutes.home),
          ),
        AppButton(
          label: 'mvp.contact_support'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.push(AppRoutes.contactSupport),
        ),
      ],
    );
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  Widget build(BuildContext context) => MedicalScreen(
        title: 'status.not_found'.tr(),
        children: [
          MedicalEmpty(
            icon: Icons.explore_off_outlined,
            title: 'status.not_found'.tr(),
            message: 'status.not_found_body'.tr(),
          ),
          AppButton(
            label: 'status.go_home'.tr(),
            isFullWidth: true,
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      );
}
