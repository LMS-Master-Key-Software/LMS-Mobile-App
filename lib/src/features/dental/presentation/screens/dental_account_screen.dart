import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/candidate_api_cubit.dart';
import '../../../../services/api/api_runtime.dart';
import '../../../../services/api/api_dto.dart';

class DeviceInfoScreen extends StatelessWidget {
  const DeviceInfoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return const _RemoteDeviceInfo();
    }
    final state = context.watch<CandidateCubit>().state;
    final (title, body) = switch (state.device) {
      DeviceStatus.current => (
          'dental.currentDevice',
          'dental.currentDeviceHint'
        ),
      DeviceStatus.mismatch => (
          'dental.deviceMismatch',
          'dental.deviceMismatchHint'
        ),
      DeviceStatus.resetRequired => (
          'dental.deviceResetRequired',
          'dental.resetByAdmin'
        ),
      DeviceStatus.restored => (
          'dental.deviceRestored',
          'dental.deviceRestoredHint'
        ),
    };
    return MedicalScreen(title: 'dental.deviceInfo'.tr(), children: [
      MedicalEmpty(
          icon: Icons.phonelink_lock_outlined,
          title: title.tr(),
          message: body.tr()),
      MedicalPanel(child: Text('dental.oneDeviceBody'.tr())),
      Text('dental.noLocalDeviceReset'.tr()),
      AppButton(
          label: 'dental.contactSupport'.tr(),
          onPressed: () => context.pushNamed('contactSupport',
              queryParameters: {'topic': 'device-reset'})),
      AppButton(
          label: 'dental.protectedContent'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('contentProtection')),
    ]);
  }
}

class ContentProtectionScreen extends StatelessWidget {
  const ContentProtectionScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'dental.protectedContent'.tr(), children: [
        MedicalPanel(
            child: AppListTile(
                title: 'dental.levelProtection'.tr(),
                subtitle: 'dental.levelProtectionBody'.tr(),
                leading: const Icon(Icons.lock_outline))),
        MedicalPanel(
            child: AppListTile(
                title: 'dental.recordingNotice'.tr(),
                subtitle: 'dental.recordingNoticeBody'.tr(),
                leading: const Icon(Icons.videocam_off_outlined))),
        MedicalPanel(
            child: AppListTile(
                title: 'dental.deviceProtection'.tr(),
                subtitle: 'dental.oneDeviceBody'.tr(),
                leading: const Icon(Icons.phonelink_lock_outlined))),
        Text('dental.protectionDemoNotice'.tr()),
      ]);
}

class DentalAnnouncementsScreen extends StatelessWidget {
  const DentalAnnouncementsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return const _RemoteAnnouncements();
    }
    return MedicalScreen(title: 'dental.announcements'.tr(), children: [
      Text('dental.demoAnnouncements'.tr()),
      MedicalPanel(
          child: AppListTile(
              title: 'dental.welcomeAnnouncement'.tr(),
              subtitle: 'dental.welcomeAnnouncementBody'.tr(),
              leading: const Icon(Icons.campaign_outlined),
              onTap: () => context.pushNamed('dentalAnnouncementDetail',
                  pathParameters: {'id': 'welcome'}))),
    ]);
  }
}

class DentalAnnouncementDetailScreen extends StatelessWidget {
  const DentalAnnouncementDetailScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteAnnouncementDetail(id: id);
    }
    return MedicalScreen(title: 'dental.announcements'.tr(), children: [
      if (id == 'welcome')
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading('dental.welcomeAnnouncement'.tr()),
          SizedBox(height: AppSpacing.md),
          Text('dental.welcomeAnnouncementBody'.tr()),
        ]))
      else
        MedicalEmpty(
            icon: Icons.error_outline,
            title: 'dental.unavailable'.tr(),
            message: 'dental.tryAgain'.tr()),
    ]);
  }
}

class _RemoteDeviceInfo extends StatefulWidget {
  const _RemoteDeviceInfo();
  @override
  State<_RemoteDeviceInfo> createState() => _RemoteDeviceInfoState();
}

class _RemoteDeviceInfoState extends State<_RemoteDeviceInfo> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (mounted) context.read<CandidateApiCubit>().loadDevice();
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.device;
    return MedicalScreen(title: 'dental.deviceInfo'.tr(), children: [
      switch (request) {
        RequestInitial() ||
        RequestLoading() =>
          const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) =>
          _RemoteFeatureFailure(failure: failure, retry: _load),
        RequestSuccess(:final data) => _deviceDetails(context, data),
      },
    ]);
  }

  Widget _deviceDetails(BuildContext context, ApiDeviceDto data) {
    return Column(children: [
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading('dental.deviceInfo'.tr()),
        Text(_deviceStatusLabel(data.status).tr()),
        if (data.registeredDevice != null)
          Text('${'dental.registeredDevice'.tr()}: '
              '${data.registeredDevice?['name'] is String ? data.registeredDevice!['name'] : '—'}'),
        if (data.boundAt != null)
          Text('${'dental.deviceBoundAt'.tr()}: ${data.boundAt}'),
        if (data.resetRequest != null)
          Text('${'dental.deviceResetStatus'.tr()}: '
              '${data.resetRequest?['status'] is String ? data.resetRequest!['status'] : '—'}'),
      ])),
      Text('dental.noLocalDeviceReset'.tr()),
      AppButton(
          label: 'dental.contactSupport'.tr(),
          onPressed: () => context.pushNamed('contactSupport',
              queryParameters: {'topic': 'device-reset'})),
    ]);
  }
}

String _deviceStatusLabel(String status) => switch (status) {
      'current' || 'registered' => 'dental.currentDevice',
      'mismatch' => 'dental.deviceMismatch',
      'reset_required' ||
      'revoked' ||
      'device_revoked' =>
        'dental.deviceRevoked',
      'locked' || 'suspended' => 'dental.deviceLocked',
      _ => 'status.server',
    };

class _RemoteAnnouncements extends StatefulWidget {
  const _RemoteAnnouncements();
  @override
  State<_RemoteAnnouncements> createState() => _RemoteAnnouncementsState();
}

class _RemoteAnnouncementsState extends State<_RemoteAnnouncements> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (mounted) context.read<CandidateApiCubit>().loadAnnouncements();
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.announcements;
    return MedicalScreen(title: 'dental.announcements'.tr(), children: [
      switch (request) {
        RequestInitial() ||
        RequestLoading() =>
          const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) =>
          _RemoteFeatureFailure(failure: failure, retry: _load),
        RequestSuccess(:final data) => data.items.isEmpty
            ? MedicalEmpty(
                icon: Icons.campaign_outlined,
                title: 'dental.announcements'.tr(),
                message: 'dental.noAnnouncementsForAccount'.tr())
            : Column(children: [
                for (final item in data.items)
                  MedicalPanel(
                      child: AppListTile(
                          title: item.title,
                          subtitle: item.publishedAt?.toLocal().toString(),
                          leading: const Icon(Icons.campaign_outlined),
                          onTap: () => context.pushNamed(
                              'dentalAnnouncementDetail',
                              pathParameters: {'id': item.id}))),
              ]),
      },
    ]);
  }
}

class _RemoteAnnouncementDetail extends StatefulWidget {
  const _RemoteAnnouncementDetail({required this.id});
  final String id;
  @override
  State<_RemoteAnnouncementDetail> createState() =>
      _RemoteAnnouncementDetailState();
}

class _RemoteAnnouncementDetailState extends State<_RemoteAnnouncementDetail> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (mounted) {
      context.read<CandidateApiCubit>().loadAnnouncement(widget.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request =
        context.watch<CandidateApiCubit>().state.announcementDetails[widget.id];
    return MedicalScreen(title: 'dental.announcements'.tr(), children: [
      switch (request) {
        null ||
        RequestInitial() ||
        RequestLoading() =>
          const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) =>
          _RemoteFeatureFailure(failure: failure, retry: _load),
        RequestSuccess(:final data) => data.body != null &&
                data.body!.isNotEmpty
            ? MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    MedicalHeading(data.title),
                    SizedBox(height: AppSpacing.md),
                    Text(data.body!),
                  ]))
            : _RemoteFeatureFailure(
                failure: const ServerFailure('Invalid announcement response.'),
                retry: _load),
      },
    ]);
  }
}

class _RemoteFeatureFailure extends StatelessWidget {
  const _RemoteFeatureFailure({required this.failure, required this.retry});
  final Failure failure;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => MedicalEmpty(
        icon: failure is ForbiddenFailure
            ? Icons.lock_outline
            : Icons.cloud_off_outlined,
        title: failure is ForbiddenFailure
            ? 'status.forbidden'.tr()
            : 'status.server'.tr(),
        message: failure.message,
        action: AppButton(label: 'status.retry'.tr(), onPressed: retry),
      );
}
