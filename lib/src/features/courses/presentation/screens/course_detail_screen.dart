import 'package:cources/src/imports/imports.dart';
import '../../../learning/presentation/bloc/learning_bloc.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/course_bloc.dart';

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.courseId});
  final String courseId;

  @override
  Widget build(BuildContext context) {
    final course = context
        .read<CourseBloc>()
        .state
        .courses
        .where((item) => item.id == courseId)
        .firstOrNull;
    if (course == null) {
      return MedicalScreen(title: 'medical.course_details'.tr(), children: [
        MedicalEmpty(
            icon: Icons.error_outline,
            title: 'mvp.unavailable'.tr(),
            message: 'mvp.course_unavailable'.tr())
      ]);
    }
    final saved = context
        .select((CourseBloc bloc) => bloc.state.savedIds.contains(courseId));
    final enrolled =
        context.select((LearningBloc bloc) => bloc.state.hasAccess(courseId));
    return MedicalScreen(
        title: 'medical.course_details'.tr(),
        bottom: Row(children: [
          PressableScale(
              child: IconButton(
                  tooltip:
                      saved ? 'medical.remove_saved'.tr() : 'medical.save'.tr(),
                  onPressed: () => context
                      .read<CourseBloc>()
                      .add(CourseSavedToggled(courseId)),
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border,
                      color: context.colors.primary))),
          SizedBox(width: AppSpacing.sm),
          Expanded(
              child: AppButton(
                  label: enrolled
                      ? 'mvp.continue_learning'.tr()
                      : course.isFree
                          ? 'mvp.enroll_free'.tr()
                          : 'mvp.enroll_paid'.tr(),
                  isFullWidth: true,
                  onPressed: () => context.pushNamed(
                      enrolled ? 'curriculum' : 'checkout',
                      pathParameters: {'id': courseId}))),
        ]),
        children: [
          Hero(
            tag: 'course-cover-${course.id}',
            child: ClipRRect(
              borderRadius: AppBorders.card,
              child: SizedBox(
                height: AppSpacing.xxxl * 3,
                width: double.infinity,
                child: ParallaxMedia(
                  child: Image.asset(
                    course.imageAsset,
                    height: double.infinity,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          Row(children: [
            Expanded(
                child: Text(course.category,
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.colors.primary))),
            Text(course.isFree ? 'mvp.free'.tr() : '\$${course.price} DEMO',
                style: context.textTheme.titleMedium?.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w700)),
          ]),
          Text(course.title,
              style: context.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          Text(
              '${course.rating} ★  ·  ${course.duration}  ·  ${course.lessons} ${'medical.lessons'.tr()}'),
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                MedicalHeading('medical.overview'.tr()),
                SizedBox(height: AppSpacing.sm),
                Text(course.description),
              ])),
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                MedicalHeading('mvp.learning_objectives'.tr()),
                for (final objective in course.objectives)
                  Padding(
                      padding: EdgeInsets.only(top: AppSpacing.sm),
                      child: Row(children: [
                        Icon(Icons.check_circle_outline,
                            color: context.colors.primary, size: AppSpacing.lg),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(objective))
                      ])),
              ])),
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                MedicalHeading('mvp.instructor'.tr()),
                SizedBox(height: AppSpacing.sm),
                Row(children: [
                  CircleAvatar(
                      child: Text(
                          course.instructor.split(' ').last.substring(0, 1))),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(course.instructor,
                            style: context.textTheme.titleMedium),
                        Text('mvp.medical_educator_demo'.tr(),
                            style: context.textTheme.bodySmall)
                      ]))
                ]),
                TextButton(
                    onPressed: () => context.pushNamed('instructorProfile',
                        pathParameters: {'id': courseId}),
                    child: Text('wave.viewInstructor'.tr())),
              ])),
          MedicalHeading('mvp.curriculum'.tr()),
          for (var index = 0; index < course.lessonItems.length; index++)
            PressableScale(
                child: MedicalPanel(
                    child: AppListTile(
                        title: course.lessonItems[index].title,
                        subtitle:
                            '${course.lessonItems[index].minutes} ${'mvp.minutes'.tr()} · ${course.lessonItems[index].type.name}',
                        leading: const Icon(Icons.play_circle_outline),
                        onTap: enrolled
                            ? () => context.pushNamed('lesson',
                                    pathParameters: {
                                      'id': courseId,
                                      'lesson': '${index + 1}'
                                    })
                            : () => context.pushNamed('checkout',
                                pathParameters: {'id': courseId})))),
          AppButton(
              label: 'wave.fullSyllabus'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('detailedSyllabus',
                  pathParameters: {'id': courseId})),
          AppButton(
              label: 'wave.resources'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('courseResources',
                  pathParameters: {'id': courseId})),
          AppButton(
              label: 'wave.announcements'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('courseAnnouncements',
                  pathParameters: {'id': courseId})),
          AppButton(
              label: 'wave.discussion'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('courseDiscussion',
                  pathParameters: {'id': courseId})),
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                MedicalHeading('mvp.reviews'.tr()),
                SizedBox(height: AppSpacing.sm),
                Text('mvp.demo_review'.tr(),
                    style: context.textTheme.bodyMedium),
                SizedBox(height: AppSpacing.sm),
                Text('mvp.demo_review_notice'.tr(),
                    style: context.textTheme.bodySmall),
              ])),
          AppButton(
              label: 'mvp.take_quiz'.tr(),
              variant: ButtonVariant.outline,
              isFullWidth: true,
              onPressed: () => context.pushNamed('quizInstructions',
                  pathParameters: {'id': courseId})),
        ]);
  }
}
