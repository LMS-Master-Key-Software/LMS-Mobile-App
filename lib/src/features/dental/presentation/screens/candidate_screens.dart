import 'package:cources/src/imports/imports.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/candidate_cubit.dart';
import '../../domain/course_entitlement.dart';
import '../../domain/dental_catalog.dart';
import '../../../../services/api/api_runtime.dart';

class CandidateWelcomeScreen extends StatefulWidget {
  const CandidateWelcomeScreen({super.key});
  @override
  State<CandidateWelcomeScreen> createState() => _CandidateWelcomeScreenState();
}

class _CandidateWelcomeScreenState extends State<CandidateWelcomeScreen> {
  bool acknowledged = false;
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'dental.welcome'.tr(), children: [
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading('dental.platform'.tr()),
          SizedBox(height: AppSpacing.sm),
          Text('dental.welcomeBody'.tr()),
        ])),
        MedicalPanel(
            child: Column(children: [
          Icon(Icons.phonelink_lock_outlined,
              color: context.colors.primary, size: AppSpacing.xxxl),
          SizedBox(height: AppSpacing.sm),
          MedicalHeading('dental.oneDevice'.tr()),
          Text('dental.oneDeviceBody'.tr()),
          CheckboxListTile(
              value: acknowledged,
              onChanged: (value) =>
                  setState(() => acknowledged = value ?? false),
              title: Text('dental.acknowledge'.tr()),
              controlAffinity: ListTileControlAffinity.leading),
        ])),
        AppButton(
            label: 'auth.sign_in'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed('login')),
        if (kDebugMode) ...[
          AppButton(
              label: 'dental.beginDemo'.tr(),
              variant: ButtonVariant.outline,
              onPressed: acknowledged
                  ? () {
                      context.read<CandidateCubit>().beginDemo(true);
                      context.pushNamed('candidateProfile');
                    }
                  : null),
          AppButton(
              label: 'dental.verificationCodeDemo'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('candidateCode')),
          Text('dental.demoNotice'.tr(), style: context.textTheme.bodySmall),
        ],
      ]);
}

class CandidateCodeScreen extends StatefulWidget {
  const CandidateCodeScreen({super.key});
  @override
  State<CandidateCodeScreen> createState() => _CandidateCodeScreenState();
}

class _CandidateCodeScreenState extends State<CandidateCodeScreen> {
  String code = '';
  String? message;
  int resendCount = 0;
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'dental.verificationCodeDemo'.tr(), children: [
        MedicalPanel(
            child: Column(children: [
          MedicalHeading('dental.emailVerification'.tr()),
          SizedBox(height: AppSpacing.sm),
          Text('dental.codeNotice'.tr()),
        ])),
        AppOtpField(
            length: 6, onChanged: (value) => setState(() => code = value)),
        if (message != null) Text(message!),
        AppButton(
            label: 'dental.verifyDemoCode'.tr(),
            onPressed: code.length != 6
                ? null
                : () => setState(() => message = code == '123456'
                    ? 'dental.codePreviewSuccess'.tr()
                    : 'dental.codeInvalid'.tr())),
        TextButton(
            onPressed: () => setState(() {
                  resendCount++;
                  message = 'dental.resendPreview'.tr();
                }),
            child: Text('dental.resendCode'.tr())),
        Text('${'dental.resendCount'.tr()}: $resendCount'),
      ]);
}

class CandidateProfileScreen extends StatefulWidget {
  const CandidateProfileScreen({super.key});
  @override
  State<CandidateProfileScreen> createState() => _CandidateProfileScreenState();
}

class _CandidateProfileScreenState extends State<CandidateProfileScreen> {
  late final TextEditingController name, email, phone, education;
  final formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    final state = context.read<CandidateCubit>().state;
    name = TextEditingController(text: state.name);
    email = TextEditingController(text: state.email);
    phone = TextEditingController(text: state.phone);
    education = TextEditingController(text: state.education);
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    education.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.watch<CandidateCubit>().state.status ==
        VerificationStatus.unregistered) {
      return MedicalScreen(title: 'dental.profileCompletion'.tr(), children: [
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'dental.notRegistered'.tr(),
            message: 'dental.registerHint'.tr(),
            action: AppButton(
                label: 'dental.beginDemo'.tr(),
                onPressed: () => context.pushNamed('candidateWelcome'))),
      ]);
    }
    return MedicalScreen(title: 'dental.profileCompletion'.tr(), children: [
      Text('dental.profileHint'.tr()),
      Form(
          key: formKey,
          child: Column(children: [
            AppTextField(
                controller: name,
                label: 'dental.fullName'.tr(),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'dental.required'.tr()
                    : null),
            SizedBox(height: AppSpacing.md),
            AppTextField(
                controller: email,
                label: 'dental.email'.tr(),
                validator: (value) => value == null || !value.contains('@')
                    ? 'dental.emailError'.tr()
                    : null),
            SizedBox(height: AppSpacing.md),
            AppTextField(controller: phone, label: 'dental.phoneOptional'.tr()),
            SizedBox(height: AppSpacing.md),
            AppTextField(
                controller: education, label: 'dental.educationOptional'.tr()),
          ])),
      AppButton(
          label: 'dental.reviewProfile'.tr(),
          onPressed: () async {
            if (formKey.currentState?.validate() != true) return;
            final cubit = context.read<CandidateCubit>();
            final saved = AppConfig.apiRuntime.mode == ApiRuntimeMode.mock
                ? cubit.saveProfile(
                    name: name.text,
                    email: email.text,
                    phone: phone.text,
                    education: education.text)
                : await cubit.saveProfileToBackend(
                    name: name.text,
                    email: email.text,
                    phone: phone.text,
                    education: education.text);
            if (!context.mounted) return;
            if (saved) {
              context.pushNamed('candidateProfileReview');
            } else {
              final request = cubit.state.backendRequest;
              final message = switch (request) {
                RequestFailure(:final failure) => failure.message,
                _ => 'auth.error_validation'.tr(),
              };
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(message)));
            }
          }),
    ]);
  }
}

class CandidateProfileReviewScreen extends StatelessWidget {
  const CandidateProfileReviewScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateCubit>().state;
    if (state.status == VerificationStatus.unregistered) {
      return MedicalScreen(title: 'dental.reviewProfile'.tr(), children: [
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'dental.notRegistered'.tr(),
            message: 'dental.registerHint'.tr())
      ]);
    }
    return MedicalScreen(title: 'dental.reviewProfile'.tr(), children: [
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading(state.name),
        Text(state.email),
        if (state.phone.isNotEmpty) Text(state.phone),
        if (state.education.isNotEmpty) Text(state.education),
      ])),
      AppButton(
          label: 'dental.edit'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('candidateProfile')),
      AppButton(
          label: 'dental.continueLearning'.tr(),
          onPressed: () => context.go(AppRoutes.home)),
    ]);
  }
}

class DentalScenarioScreen extends StatelessWidget {
  const DentalScenarioScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final candidate = context.watch<CandidateCubit>().state;
    return MedicalScreen(title: 'dental.demoScenarios'.tr(), children: [
      Text('dental.debugNotice'.tr()),
      for (final (status, level, label) in <(VerificationStatus, int?, String)>[
        (
          VerificationStatus.profileIncomplete,
          null,
          'dental.profileIncomplete'
        ),
        (VerificationStatus.pending, null, 'dental.pending'),
        (VerificationStatus.rejected, null, 'dental.rejected'),
        (VerificationStatus.approved, 1, 'dental.approvedLevel1'),
        (VerificationStatus.approved, 2, 'dental.approvedLevel2'),
        (VerificationStatus.blocked, null, 'dental.blocked'),
      ])
        MedicalPanel(
            child: AppListTile(
                title: label.tr(),
                onTap: () {
                  context
                      .read<CandidateCubit>()
                      .setDemoScenario(status, level: level);
                  context.pop();
                })),
      for (final (device, label) in <(DeviceStatus, String)>[
        (DeviceStatus.current, 'dental.currentDevice'),
        (DeviceStatus.mismatch, 'dental.deviceMismatch'),
        (DeviceStatus.resetRequired, 'dental.deviceResetRequired'),
        (DeviceStatus.restored, 'dental.deviceRestored'),
      ])
        MedicalPanel(
            child: AppListTile(
                title: label.tr(),
                onTap: () {
                  context.read<CandidateCubit>().setDemoDevice(device);
                  context.pop();
                })),
      if (candidate.status == VerificationStatus.approved &&
          candidate.level != null) ...[
        MedicalHeading('dental.demoActivateCourse'.tr()),
        for (final module in DentalCatalog.modules
            .where((item) => item.level == candidate.level)) ...[
          MedicalPanel(
              child: AppListTile(
                  title: module.title,
                  subtitle: candidate.entitlementStatus(module.id)?.name ??
                      'dental.courseLocked'.tr(),
                  leading: const Icon(Icons.school_outlined),
                  onTap: () => context
                      .read<CandidateCubit>()
                      .activateDemoCourse(module.id,
                          expiresAt:
                              DateTime.now().add(const Duration(days: 30))))),
          if (candidate.entitlements.containsKey(module.id))
            Wrap(spacing: AppSpacing.sm, children: [
              TextButton(
                  onPressed: () => context
                      .read<CandidateCubit>()
                      .setDemoCourseStatus(
                          module.id, CourseEntitlementStatus.revoked),
                  child: Text('dental.demoRevokeCourse'.tr())),
              TextButton(
                  onPressed: () => context
                      .read<CandidateCubit>()
                      .setDemoCourseStatus(
                          module.id, CourseEntitlementStatus.suspended),
                  child: Text('dental.demoSuspendCourse'.tr())),
              TextButton(
                  onPressed: () => context
                      .read<CandidateCubit>()
                      .setDemoCourseStatus(
                          module.id, CourseEntitlementStatus.expired),
                  child: Text('dental.demoExpireCourse'.tr())),
            ]),
        ],
      ],
    ]);
  }
}
