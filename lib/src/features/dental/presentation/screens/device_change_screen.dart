import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/device_session_cubit.dart';
import 'academy_shared.dart';

/// Single-device enforcement. A 403 from any endpoint means the account is
/// active elsewhere; the only way out is an administrator-approved request.
class DeviceChangeScreen extends StatefulWidget {
  const DeviceChangeScreen({super.key});

  @override
  State<DeviceChangeScreen> createState() => _DeviceChangeScreenState();
}

class _DeviceChangeScreenState extends State<DeviceChangeScreen> {
  final _reason = TextEditingController();

  void _load() => context.read<DeviceSessionCubit>().load();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok =
        await context.read<DeviceSessionCubit>().requestChange(_reason.text);
    if (!mounted) return;
    if (ok) {
      _reason.clear();
      showGlobalToast(message: 'dental.deviceRequestSent'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<DeviceSessionCubit>();
    final state = cubit.state;
    return MedicalScreen(
      title: 'dental.deviceChangeTitle'.tr(),
      onRefresh: () async => _load(),
      children: [
        const MockModeBanner(),
        academyState<DeviceSessionDto>(
          state.session,
          onRetry: _load,
          success: (session) {
            final open = session.openRequest;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MedicalPanel(
                  child: Row(
                    children: [
                      Icon(
                        session.boundToThisDevice
                            ? Icons.phone_iphone
                            : Icons.phonelink_erase_outlined,
                        color: session.boundToThisDevice
                            ? context.appColors.success
                            : context.colors.error,
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.boundToThisDevice
                                  ? 'dental.deviceBoundHere'.tr()
                                  : 'dental.deviceBoundElsewhere'.tr(),
                              style: context.textTheme.bodyMedium,
                            ),
                            if (session.deviceName != null) ...[
                              SizedBox(height: AppSpacing.xs),
                              Text(session.deviceName!,
                                  style: context.textTheme.labelSmall),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                if (open != null && open.status == DeviceChangeStatus.pending)
                  MedicalEmpty(
                    icon: Icons.hourglass_empty_outlined,
                    title: 'dental.deviceChangeTitle'.tr(),
                    message: 'dental.deviceRequestPending'.tr(),
                  )
                else ...[
                  Text('dental.deviceRequestReason'.tr(),
                      style: context.textTheme.bodyMedium),
                  SizedBox(height: AppSpacing.sm),
                  AppTextArea(
                      controller: _reason,
                      label: 'dental.deviceRequestReason'.tr()),
                  if (state.requestFailure != null) ...[
                    SizedBox(height: AppSpacing.sm),
                    Text(state.requestFailure!.message,
                        style: context.textTheme.bodySmall
                            ?.copyWith(color: context.colors.error)),
                  ],
                  SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: 'dental.deviceRequestSubmit'.tr(),
                    isLoading: state.submitting,
                    onPressed:
                        state.submitting ? null : () => unawaited(_submit()),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
