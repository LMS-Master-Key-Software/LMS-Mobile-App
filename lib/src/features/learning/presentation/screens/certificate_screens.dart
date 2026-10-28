import 'dart:io';
import 'package:cources/src/imports/imports.dart';
import '../../../courses/presentation/bloc/course_bloc.dart';
import '../../../profile/presentation/bloc/profile_cubit.dart';
import '../bloc/learning_bloc.dart';
import '../widgets/medical_ui.dart';
import 'learning_screens.dart';

class MyCertificatesScreen extends StatelessWidget {
  const MyCertificatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final courses = context.read<CourseBloc>().state.courses;
    final state = context.watch<LearningBloc>().state;
    final enrolled =
        courses.where((course) => state.hasAccess(course.id)).toList();
    return MedicalScreen(title: 'mvp.my_certificates'.tr(), children: [
      Text('mvp.demo_certificate_notice'.tr(),
          style: context.textTheme.bodySmall),
      if (enrolled.isEmpty)
        MedicalEmpty(
            icon: Icons.workspace_premium_outlined,
            title: 'mvp.no_certificates'.tr(),
            message: 'mvp.enroll_to_earn'.tr()),
      for (final course in enrolled)
        MedicalPanel(
            child: AppListTile(
          leading: Icon(
              state.certificateEligible(course)
                  ? Icons.workspace_premium
                  : Icons.lock_outline,
              color: context.colors.primary),
          title: course.title,
          subtitle: state.certificateEligible(course)
              ? 'mvp.demo_certificate_ready'.tr()
              : 'mvp.certificate_locked'.tr(),
          onTap: () => context
              .pushNamed('certificate', pathParameters: {'id': course.id}),
        )),
    ]);
  }
}

class CertificateScreen extends StatelessWidget {
  const CertificateScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = learningCourse(context, courseId);
    if (course == null) {
      return MedicalScreen(
          title: 'mvp.certificate'.tr(),
          children: [Text('mvp.course_unavailable'.tr())]);
    }
    final state = context.watch<LearningBloc>().state;
    final eligible = state.certificateEligible(course);
    final profileName = context.watch<ProfileCubit>().state;
    return MedicalScreen(title: 'mvp.certificate'.tr(), children: [
      if (!eligible)
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'mvp.certificate_locked'.tr(),
            message: 'mvp.certificate_requirements'.tr()),
      if (eligible) ...[
        MedicalPanel(
            child: Column(children: [
          Icon(Icons.workspace_premium_outlined,
              size: AppSpacing.xxxl, color: context.colors.secondary),
          SizedBox(height: AppSpacing.md),
          Text('mvp.demo_certificate'.tr(),
              style: context.textTheme.headlineSmall?.copyWith(
                  color: context.colors.primary, fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.sm),
          Text('mvp.awarded_to'.tr()),
          Text(profileName, style: context.textTheme.titleLarge),
          SizedBox(height: AppSpacing.sm),
          Text('mvp.for_completing'.tr()),
          Text(course.title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.lg),
          Text('mvp.no_accreditation'.tr(),
              textAlign: TextAlign.center, style: context.textTheme.bodySmall),
        ])),
        AppButton(
            label: 'mvp.preview_certificate'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                        title: Text('mvp.demo_certificate'.tr()),
                        content: Text(
                            '$profileName\n${course.title}\n${'mvp.no_accreditation'.tr()}'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text('mvp.close'.tr()))
                        ]))),
        AppButton(
            label: 'mvp.save_demo_copy'.tr(),
            isFullWidth: true,
            onPressed: () async {
              try {
                final directory = await getApplicationDocumentsDirectory();
                final file =
                    File('${directory.path}/demo_certificate_${course.id}.txt');
                await file.writeAsString(
                    'DEMO CERTIFICATE\n$profileName\n${course.title}\nNot accredited. For local app demonstration only.');
                if (context.mounted) {
                  showGlobalToast(
                      message: 'mvp.demo_copy_saved'.tr(), status: 'success');
                }
              } catch (error) {
                debugPrint('Demo certificate save failed: $error');
                if (context.mounted) {
                  showGlobalToast(
                      message: 'mvp.save_failed'.tr(), status: 'error');
                }
              }
            }),
        AppButton(
            label: 'mvp.copy_certificate'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () async {
              try {
                await Clipboard.setData(ClipboardData(
                    text:
                        'DEMO certificate: $profileName — ${course.title}. Not accredited.'));
                if (context.mounted) {
                  showGlobalToast(
                      message: 'mvp.copied'.tr(), status: 'success');
                }
              } catch (error) {
                debugPrint('Demo certificate copy failed: $error');
                if (context.mounted) {
                  showGlobalToast(
                      message: 'mvp.save_failed'.tr(), status: 'error');
                }
              }
            }),
      ],
    ]);
  }
}
