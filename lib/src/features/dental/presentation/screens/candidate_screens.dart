import 'package:cources/src/imports/imports.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../../data/document_selection_service.dart';
import '../bloc/candidate_cubit.dart';
import '../../domain/course_entitlement.dart';
import '../../domain/dental_catalog.dart';
import '../../../../services/api/api_runtime.dart';
import '../../../../services/api/candidate_api_gateway.dart';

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
            label: 'auth.sign_up'.tr(),
            onPressed: acknowledged ? () => context.pushNamed('signup') : null),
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
          label: 'dental.continueVerification'.tr(),
          onPressed: () => context.pushNamed(
              state.status == VerificationStatus.approved
                  ? 'verificationStatus'
                  : 'documentVerification')),
    ]);
  }
}

class DocumentVerificationScreen extends StatefulWidget {
  const DocumentVerificationScreen({super.key});
  @override
  State<DocumentVerificationScreen> createState() =>
      _DocumentVerificationScreenState();
}

class _DocumentVerificationScreenState
    extends State<DocumentVerificationScreen> {
  bool busy = false;
  double uploadProgress = 0;
  bool failNextDemoUpload = false;
  bool uploadFailed = false;
  int uploadGeneration = 0;
  CandidateCubit? activeUploadCubit;
  Uint8List? selectedDocumentBytes;
  CancelToken? uploadCancelToken;
  String? uploadErrorMessage;
  bool uploadedAwaitingRefresh = false;

  @override
  void dispose() {
    uploadGeneration++;
    uploadCancelToken?.cancel();
    if (busy) activeUploadCubit?.cancelDemoUpload();
    super.dispose();
  }

  void _cancelUpload() {
    if (!busy) return;
    uploadGeneration++;
    uploadCancelToken?.cancel();
    context.read<CandidateCubit>().cancelDemoUpload();
    activeUploadCubit = null;
    setState(() {
      busy = false;
      uploadProgress = 0;
      failNextDemoUpload = false;
      uploadFailed = false;
      uploadErrorMessage = null;
      uploadedAwaitingRefresh = false;
    });
  }

  Future<void> _selectDocument() async {
    try {
      final real = AppConfig.apiRuntime.mode == ApiRuntimeMode.real;
      final selection = real
          ? await const DocumentSelectionService().selectDocumentData()
          : null;
      final name = real
          ? selection?.name
          : await const DocumentSelectionService().selectDocumentName();
      if (!mounted || name == null) return;
      selectedDocumentBytes = selection?.bytes;
      context.read<CandidateCubit>().selectDemoDocument(name);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('dental.fileSelectionError'.tr())));
      }
    }
  }

  Future<void> _upload() async {
    final bloc = context.read<CandidateCubit>();
    final real = AppConfig.apiRuntime.mode == ApiRuntimeMode.real;
    if (real && selectedDocumentBytes == null) {
      setState(() {
        uploadFailed = true;
        uploadErrorMessage = 'dental.fileSelectionError'.tr();
      });
      return;
    }
    final replacing = bloc.state.status == VerificationStatus.rejected ||
        bloc.state.status == VerificationStatus.pending ||
        bloc.state.status == VerificationStatus.approved;
    bloc.beginUpload();
    if (bloc.state.status != VerificationStatus.uploading) return;
    activeUploadCubit = bloc;
    setState(() {
      busy = true;
      uploadProgress = 0;
      uploadFailed = false;
      uploadedAwaitingRefresh = false;
    });
    final generation = ++uploadGeneration;
    if (real) {
      uploadCancelToken = CancelToken();
      final gateway = context.read<CandidateApiGateway>();
      void progress(int sent, int total) {
        if (mounted && generation == uploadGeneration && total > 0) {
          setState(() => uploadProgress = sent / total);
        }
      }

      final result = replacing
          ? await gateway.replaceDocument(
              selectedDocumentBytes!, bloc.state.documentName!,
              cancelToken: uploadCancelToken, onProgress: progress)
          : await gateway.uploadDocument(
              selectedDocumentBytes!, bloc.state.documentName!,
              cancelToken: uploadCancelToken, onProgress: progress);
      if (!mounted || generation != uploadGeneration) return;
      uploadCancelToken = null;
      activeUploadCubit = null;
      final failure = result.getLeft().toNullable();
      if (failure != null) {
        bloc.failDemoUpload();
        setState(() {
          busy = false;
          uploadFailed = true;
          uploadErrorMessage = failure.message;
        });
        return;
      }
      await bloc.refreshFromBackend();
      if (!mounted) return;
      if (bloc.state.backendRequest is RequestFailure) {
        final failure = (bloc.state.backendRequest as RequestFailure).failure;
        setState(() {
          busy = false;
          uploadFailed = true;
          uploadErrorMessage = failure.message;
          uploadedAwaitingRefresh = true;
        });
        return;
      }
      setState(() => busy = false);
      context.pushNamed('verificationStatus');
      return;
    }
    for (var step = 1; step <= 10; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 90));
      if (!mounted || generation != uploadGeneration) return;
      setState(() => uploadProgress = step / 10);
      if (failNextDemoUpload && step == 6) {
        bloc.failDemoUpload();
        activeUploadCubit = null;
        setState(() {
          busy = false;
          failNextDemoUpload = false;
          uploadFailed = true;
        });
        return;
      }
    }
    if (!mounted) return;
    bloc.finishDemoUpload();
    activeUploadCubit = null;
    setState(() => busy = false);
    context.pushNamed('verificationStatus');
  }

  Future<void> _retryStatusRefresh() async {
    setState(() => busy = true);
    final bloc = context.read<CandidateCubit>();
    await bloc.refreshFromBackend();
    if (!mounted) return;
    final request = bloc.state.backendRequest;
    if (request case RequestFailure(:final failure)) {
      setState(() {
        busy = false;
        uploadErrorMessage = failure.message;
      });
      return;
    }
    setState(() {
      busy = false;
      uploadedAwaitingRefresh = false;
      uploadFailed = false;
    });
    context.pushNamed('verificationStatus');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateCubit>().state;
    if ((state.status == VerificationStatus.unregistered ||
            state.status == VerificationStatus.profileIncomplete) &&
        !uploadedAwaitingRefresh) {
      return MedicalScreen(
          title: 'dental.documentVerification'.tr(),
          children: [
            MedicalEmpty(
                icon: Icons.lock_outline,
                title: 'dental.profileIncomplete'.tr(),
                message: 'dental.completeProfileHint'.tr(),
                action: AppButton(
                    label: 'dental.completeProfile'.tr(),
                    onPressed: () => context.pushNamed('candidateProfile'))),
          ]);
    }
    return MedicalScreen(title: 'dental.documentVerification'.tr(), children: [
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading('dental.documentRequirements'.tr()),
        SizedBox(height: AppSpacing.sm),
        Text('dental.documentInstructions'.tr()),
      ])),
      Text((AppConfig.apiRuntime.mode == ApiRuntimeMode.mock
              ? 'dental.demoFileNotice'
              : 'dental.realUploadNotice')
          .tr()),
      AppButton(
          label: 'dental.selectLocalFile'.tr(),
          variant: ButtonVariant.outline,
          onPressed: busy ? null : _selectDocument),
      if (AppConfig.apiRuntime.mode == ApiRuntimeMode.mock)
        Text('dental.documentSelectionNotice'.tr(),
            style: context.textTheme.bodySmall),
      if (AppConfig.apiRuntime.mode == ApiRuntimeMode.mock)
        for (final sample in [
          'student_identity_demo.pdf',
          'graduate_document_demo.jpg'
        ])
          MedicalPanel(
              child: AppListTile(
                  title: sample,
                  subtitle: 'dental.sampleFile'.tr(),
                  leading: Icon(
                      state.documentName == sample
                          ? Icons.check_circle
                          : Icons.insert_drive_file_outlined,
                      color: context.colors.primary),
                  onTap: busy
                      ? null
                      : () => context
                          .read<CandidateCubit>()
                          .selectDemoDocument(sample))),
      if (state.documentName != null)
        MedicalPanel(
            child: Column(children: [
          AppListTile(
              title: state.documentName!,
              subtitle: 'dental.previewSelected'.tr(),
              leading: Icon(state.documentName!.toLowerCase().endsWith('.pdf')
                  ? Icons.picture_as_pdf_outlined
                  : Icons.image_outlined)),
          AppButton(
              label: 'dental.replaceDocument'.tr(),
              variant: ButtonVariant.outline,
              onPressed: busy ? null : _selectDocument),
        ])),
      if (busy) ...[
        LinearProgressIndicator(value: uploadProgress),
        Text('${(uploadProgress * 100).round()}% · ${'dental.uploading'.tr()}'),
        AppButton(
            label: 'mvp.cancel'.tr(),
            variant: ButtonVariant.outline,
            onPressed: _cancelUpload),
      ],
      if (uploadFailed)
        MedicalPanel(
            child: Column(children: [
          Text(uploadErrorMessage ?? 'dental.demoUploadError'.tr()),
          AppButton(
              label: (AppConfig.apiRuntime.mode == ApiRuntimeMode.mock
                      ? 'dental.retryUpload'
                      : 'dental.retryDocumentUpload')
                  .tr(),
              onPressed:
                  uploadedAwaitingRefresh ? _retryStatusRefresh : _upload),
        ])),
      if (AppConfig.apiRuntime.mode == ApiRuntimeMode.mock)
        AppButton(
            label: 'dental.simulateUploadError'.tr(),
            variant: ButtonVariant.outline,
            onPressed:
                busy ? null : () => setState(() => failNextDemoUpload = true)),
      if (AppConfig.apiRuntime.mode == ApiRuntimeMode.mock)
        AppButton(
            label: busy
                ? 'dental.uploading'.tr()
                : 'dental.submitDemoDocument'.tr(),
            onPressed: state.documentName == null || busy ? null : _upload),
      if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real)
        AppButton(
            label: 'dental.submitDocument'.tr(),
            onPressed: state.documentName == null || busy ? null : _upload),
    ]);
  }
}

class VerificationStatusScreen extends StatelessWidget {
  const VerificationStatusScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateCubit>().state;
    final (icon, title, body) = switch (state.status) {
      VerificationStatus.unregistered => (
          Icons.person_outline,
          'dental.notRegistered',
          'dental.registerHint'
        ),
      VerificationStatus.profileIncomplete => (
          Icons.edit_note_outlined,
          'dental.profileIncomplete',
          'dental.completeProfileHint'
        ),
      VerificationStatus.notSubmitted => (
          Icons.upload_file_outlined,
          'dental.notSubmitted',
          'dental.submitHint'
        ),
      VerificationStatus.uploading => (
          Icons.cloud_upload_outlined,
          'dental.uploading',
          'dental.demoFileNotice'
        ),
      VerificationStatus.pending => (
          Icons.hourglass_top_outlined,
          'dental.pending',
          'dental.pendingHint'
        ),
      VerificationStatus.approved => (
          Icons.verified_outlined,
          'dental.approved',
          'dental.approvedHint'
        ),
      VerificationStatus.rejected => (
          Icons.error_outline,
          'dental.rejected',
          'dental.rejectedHint'
        ),
      VerificationStatus.blocked => (
          Icons.block_outlined,
          'dental.blocked',
          'dental.blockedHint'
        ),
    };
    return MedicalScreen(title: 'dental.verificationStatus'.tr(), children: [
      MedicalEmpty(icon: icon, title: title.tr(), message: body.tr()),
      if (state.rejectionReason?.isNotEmpty ?? false)
        MedicalPanel(child: Text(state.rejectionReason!)),
      if (state.documentName != null)
        MedicalPanel(
            child: AppListTile(
                title: state.documentName!,
                subtitle: 'dental.sampleFile'.tr())),
      if (state.status == VerificationStatus.profileIncomplete)
        AppButton(
            label: 'dental.completeProfile'.tr(),
            onPressed: () => context.pushNamed('candidateProfile')),
      if (state.status == VerificationStatus.notSubmitted ||
          state.status == VerificationStatus.rejected)
        AppButton(
            label: state.status == VerificationStatus.rejected
                ? 'dental.resubmit'.tr()
                : 'dental.selectDocument'.tr(),
            onPressed: () => context.pushNamed('documentVerification')),
      if (state.status == VerificationStatus.approved)
        AppButton(
            label: 'dental.myLevel'.tr(),
            onPressed: () => context.pushNamed('myLevel')),
      if (state.status == VerificationStatus.unregistered && kDebugMode)
        AppButton(
            label: 'dental.beginDemo'.tr(),
            onPressed: () => context.pushNamed('candidateWelcome')),
      if (state.status == VerificationStatus.unregistered && !kDebugMode)
        AppButton(
            label: 'auth.sign_up'.tr(),
            onPressed: () => context.pushNamed('candidateWelcome')),
      if (state.status == VerificationStatus.blocked ||
          state.status == VerificationStatus.pending)
        AppButton(
            label: 'mvp.contact_support'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed('contactSupport')),
      if (kDebugMode)
        AppButton(
            label: 'dental.demoScenarios'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed('dentalScenarios')),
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
