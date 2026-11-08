import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/config/app_brand.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/features/profile/presentation/bloc/notification_preferences_cubit.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutAcademyScreen extends StatelessWidget {
  const AboutAcademyScreen({super.key});

  @override
  Widget build(BuildContext context) => MedicalScreen(
        title: 'account.about'.tr(),
        children: [
          MedicalEmpty(
            icon: Icons.school_outlined,
            title: AppBrand.displayName,
            message: 'account.about_body'.tr(),
          ),
          const _PlatformAppVersion(),
          MedicalPanel(
            child: AppListTile(
              title: 'legal.terms_title'.tr(),
              leading: const Icon(Icons.description_outlined),
              onTap: () => context.push(AppRoutes.terms),
            ),
          ),
          MedicalPanel(
            child: AppListTile(
              title: 'legal.privacy_title'.tr(),
              leading: const Icon(Icons.privacy_tip_outlined),
              onTap: () => context.push(AppRoutes.privacy),
            ),
          ),
          MedicalPanel(
            child: AppListTile(
              title: 'mvp.help_support'.tr(),
              leading: const Icon(Icons.support_agent_outlined),
              onTap: () => context.push(AppRoutes.helpSupport),
            ),
          ),
        ],
      );
}

class _PlatformAppVersion extends StatefulWidget {
  const _PlatformAppVersion();

  @override
  State<_PlatformAppVersion> createState() => _PlatformAppVersionState();
}

class _PlatformAppVersionState extends State<_PlatformAppVersion> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => MedicalPanel(
        child: FutureBuilder<PackageInfo>(
          future: _packageInfo,
          builder: (context, snapshot) {
            final info = snapshot.data;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MedicalHeading('account.app_info'.tr()),
                if (info != null) ...[
                  Text('account.version'.tr(args: [info.version])),
                  Text('account.build'.tr(args: [info.buildNumber])),
                ] else if (snapshot.hasError)
                  Text('account.app_info_unavailable'.tr()),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const CircularProgressIndicator(),
              ],
            );
          },
        ),
      );
}

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<NotificationPreferencesCubit>().state;
    final remote = context.read<NotificationPreferencesCubit>().remoteRequest;
    return MedicalScreen(
        title: 'account.notification_settings'.tr(),
        children: [
          Text('account.notification_note'.tr(),
              style: context.textTheme.bodySmall),
          if (remote is RequestLoading)
            const Center(child: CircularProgressIndicator()),
          if (remote case RequestFailure(:final failure))
            MedicalEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'status.server'.tr(),
              message: failure.message,
              action: AppButton(
                label: 'status.retry'.tr(),
                onPressed: () => context
                    .read<NotificationPreferencesCubit>()
                    .refreshRemote(),
              ),
            ),
          for (final entry in preferences.entries)
            if (entry.key != 'verification' && entry.key != 'announcements')
              MedicalPanel(
                child: AppSwitch(
                  key: Key('notification_${entry.key}'),
                  label: 'account.notification_${entry.key}'.tr(),
                  value: entry.value,
                  enabled: context.read<NotificationPreferencesCubit>().canEdit,
                  onChanged: (enabled) => context
                      .read<NotificationPreferencesCubit>()
                      .setEnabled(entry.key, enabled),
                ),
              ),
          AppButton(
            label: 'medical.notifications'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.push(AppRoutes.notifications),
          ),
        ]);
  }
}

/// A request workflow only; deletion requires authenticated backend support.
class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  bool acknowledged = false;
  bool requestPrepared = false;

  @override
  Widget build(BuildContext context) => MedicalScreen(
        title: 'account.delete'.tr(),
        children: [
          MedicalEmpty(
            icon: Icons.person_remove_outlined,
            title: 'account.delete'.tr(),
            message: 'account.delete_body'.tr(),
          ),
          MedicalPanel(child: Text('account.delete_backend'.tr())),
          AppCheckbox(
            value: acknowledged,
            label: 'account.delete_ack'.tr(),
            onChanged: (value) => setState(() => acknowledged = value ?? false),
          ),
          if (requestPrepared)
            MedicalPanel(child: Text('account.delete_prepared'.tr())),
          AppButton(
            label: 'account.prepare_request'.tr(),
            isFullWidth: true,
            onPressed: acknowledged ? _confirmPreparation : null,
          ),
          AppButton(
            label: 'mvp.contact_support'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.pushNamed('contactSupport',
                queryParameters: {'topic': 'deletion'}),
          ),
        ],
      );

  Future<void> _confirmPreparation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('account.delete'.tr()),
        content: Text('account.delete_backend'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('mvp.cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('account.prepare_request'.tr()),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && mounted) {
      setState(() => requestPrepared = true);
    }
  }
}
