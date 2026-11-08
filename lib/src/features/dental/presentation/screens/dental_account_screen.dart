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
          const MedicalListSkeleton(items: 2),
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
