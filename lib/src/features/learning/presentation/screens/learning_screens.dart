import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/study/presentation/bloc/study_cubit.dart';
import '../../../courses/domain/entities/medical_course.dart';
import '../../../courses/presentation/bloc/course_bloc.dart';
import '../../../courses/presentation/widgets/medical_course_card.dart';
import '../bloc/learning_bloc.dart';
import '../widgets/medical_ui.dart';

MedicalCourse? learningCourse(BuildContext context, String id) {
  for (final course in context.read<CourseBloc>().state.courses) {
    if (course.id == id) return course;
  }
  return null;
}

class MyLearningScreen extends StatefulWidget {
  const MyLearningScreen({super.key});
  @override
  State<MyLearningScreen> createState() => _MyLearningScreenState();
}

class _MyLearningScreenState extends State<MyLearningScreen> {
  int filter = 0;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<LearningBloc>().state;
    final courses = context.read<CourseBloc>().state.courses.where((course) {
      if (!state.hasAccess(course.id)) return false;
      if (filter == 1) return state.progress(course) < 1;
      if (filter == 2) return state.progress(course) == 1;
      return true;
    }).toList();
    return MedicalScreen(title: 'mvp.my_learning'.tr(), children: [
      Wrap(spacing: AppSpacing.sm, children: [
        for (var i = 0; i < 3; i++)
          ChoiceChip(
              label: Text([
                'mvp.all'.tr(),
                'mvp.in_progress'.tr(),
                'mvp.completed'.tr()
              ][i]),
              selected: filter == i,
              onSelected: (_) => setState(() => filter = i)),
      ]),
      if (courses.isEmpty)
        MedicalEmpty(
            icon: Icons.school_outlined,
            title: 'mvp.no_enrollments'.tr(),
            message: 'mvp.explore_to_enroll'.tr(),
            action: AppButton(
                label: 'medical.explore_courses'.tr(),
                onPressed: () => context.go(AppRoutes.home))),
      for (final course in courses)
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalCourseCard(course: course, compact: true),
          SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
              value: state.progress(course),
              color: context.colors.primary,
              backgroundColor: context.colors.primaryContainer),
          SizedBox(height: AppSpacing.sm),
          Text(
              '${state.completedCount(course.id)}/${course.lessonItems.length} ${'medical.lessons'.tr()}'),
          SizedBox(height: AppSpacing.sm),
          AppButton(
              label: 'mvp.continue_learning'.tr(),
              isFullWidth: true,
              onPressed: () => context
                  .pushNamed('curriculum', pathParameters: {'id': course.id})),
        ])),
    ]);
  }
}

class CurriculumScreen extends StatelessWidget {
  const CurriculumScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = learningCourse(context, courseId);
    if (course == null) {
      return MedicalScreen(title: 'mvp.curriculum'.tr(), children: [
        MedicalEmpty(
            icon: Icons.error_outline,
            title: 'mvp.unavailable'.tr(),
            message: 'mvp.course_unavailable'.tr())
      ]);
    }
    final state = context.watch<LearningBloc>().state;
    if (!state.hasAccess(courseId)) {
      return MedicalScreen(title: 'mvp.curriculum'.tr(), children: [
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'mvp.locked_course'.tr(),
            message: 'mvp.enroll_to_access'.tr(),
            action: AppButton(
                label: 'mvp.view_enrollment'.tr(),
                onPressed: () => context
                    .pushNamed('checkout', pathParameters: {'id': courseId})))
      ]);
    }
    return MedicalScreen(title: 'mvp.curriculum'.tr(), children: [
      MedicalHeading(course.title),
      Text('mvp.demo_learning_notice'.tr(), style: context.textTheme.bodySmall),
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            '${(state.progress(course) * 100).round()}% ${'mvp.complete'.tr()}',
            style: context.textTheme.titleMedium),
        SizedBox(height: AppSpacing.sm),
        LinearProgressIndicator(value: state.progress(course)),
      ])),
      for (var index = 0; index < course.lessonItems.length; index++)
        MedicalPanel(
            child: AppListTile(
          leading: Icon(
              state.completedLessons[courseId]?.contains(index) ?? false
                  ? Icons.check_circle
                  : state.lessonUnlocked(courseId, index)
                      ? Icons.play_circle_outline
                      : Icons.lock_outline,
              color: context.colors.primary),
          title: course.lessonItems[index].title,
          subtitle:
              '${course.lessonItems[index].minutes} ${'mvp.minutes'.tr()} · ${course.lessonItems[index].type.name}',
          onTap: state.lessonUnlocked(courseId, index)
              ? () => context.pushNamed('lesson',
                  pathParameters: {'id': courseId, 'lesson': '${index + 1}'})
              : null,
        )),
      AppButton(
          label: 'mvp.take_quiz'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context
              .pushNamed('quizInstructions', pathParameters: {'id': courseId})),
      AppButton(
          label: 'mvp.certificate'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context
              .pushNamed('certificate', pathParameters: {'id': courseId})),
    ]);
  }
}

class LearningLessonScreen extends StatelessWidget {
  const LearningLessonScreen(
      {super.key, required this.courseId, required this.lesson});
  final String courseId;
  final int lesson;
  @override
  Widget build(BuildContext context) {
    final course = learningCourse(context, courseId);
    if (course == null || lesson < 1 || lesson > course.lessonItems.length) {
      return MedicalScreen(title: 'medical.lesson'.tr(), children: [
        MedicalEmpty(
            icon: Icons.error_outline,
            title: 'mvp.unavailable'.tr(),
            message: 'mvp.lesson_unavailable'.tr())
      ]);
    }
    final state = context.watch<LearningBloc>().state;
    final index = lesson - 1;
    if (!state.lessonUnlocked(courseId, index)) {
      return MedicalScreen(title: 'medical.lesson'.tr(), children: [
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'mvp.locked_lesson'.tr(),
            message: 'mvp.complete_previous'.tr(),
            action: AppButton(
                label: 'mvp.back_curriculum'.tr(),
                onPressed: () => context.pop()))
      ]);
    }
    final item = course.lessonItems[index];
    final typeIcon = switch (item.type) {
      MedicalLessonType.video => Icons.play_circle_outline,
      MedicalLessonType.document => Icons.picture_as_pdf_outlined,
      MedicalLessonType.caseStudy => Icons.medical_information_outlined
    };
    return MedicalScreen(title: 'medical.lesson'.tr(), children: [
      Container(
          height: AppSpacing.xxxl * 3,
          decoration: BoxDecoration(
              color: context.colors.primaryContainer,
              borderRadius: AppBorders.card),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(typeIcon,
                color: context.colors.primary, size: AppSpacing.xxxl),
            SizedBox(height: AppSpacing.sm),
            Text(
                item.type == MedicalLessonType.video
                    ? 'mvp.video_demo'.tr()
                    : item.type == MedicalLessonType.document
                        ? 'mvp.document_demo'.tr()
                        : 'mvp.case_demo'.tr(),
                textAlign: TextAlign.center)
          ])),
      MedicalHeading(item.title),
      Text('${item.minutes} ${'mvp.minutes'.tr()} · ${course.title}'),
      MedicalPanel(child: Text(item.summary)),
      if (item.resource != null)
        MedicalPanel(
            child: AppListTile(
                title: 'mvp.lesson_resource'.tr(),
                subtitle: item.resource,
                leading: const Icon(Icons.attach_file),
                onTap: () => showGlobalToast(
                    message: 'mvp.demo_resource'.tr(), status: 'info'))),
      Text('mvp.content_unavailable'.tr(),
          style: context.textTheme.bodySmall
              ?.copyWith(color: context.colors.onSurfaceVariant)),
      AppButton(
          label: 'wave.lessonNotes'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('lessonNotes',
              pathParameters: {'id': courseId, 'lesson': '$lesson'})),
      AppButton(
          label: context
                  .watch<StudyCubit>()
                  .state
                  .bookmarkedLessons
                  .contains('$courseId:$lesson')
              ? 'wave.removeBookmark'.tr()
              : 'wave.bookmarkLesson'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () =>
              context.read<StudyCubit>().toggleLesson(courseId, lesson)),
      AppButton(
          label: state.completedLessons[courseId]?.contains(index) ?? false
              ? 'mvp.completed'.tr()
              : 'mvp.mark_completed'.tr(),
          isFullWidth: true,
          onPressed: () => context
              .read<LearningBloc>()
              .add(LessonCompletionRequested(courseId, index))),
      Row(children: [
        Expanded(
            child: AppButton(
                label: 'mvp.previous'.tr(),
                variant: ButtonVariant.outline,
                onPressed: index > 0
                    ? () => context.pushReplacementNamed('lesson',
                        pathParameters: {'id': courseId, 'lesson': '$index'})
                    : null)),
        SizedBox(width: AppSpacing.sm),
        Expanded(
            child: AppButton(
                label: 'mvp.next'.tr(),
                onPressed: index + 1 < course.lessonItems.length &&
                        (state.completedLessons[courseId]?.contains(index) ??
                            false)
                    ? () => context.pushReplacementNamed('lesson',
                            pathParameters: {
                              'id': courseId,
                              'lesson': '${lesson + 1}'
                            })
                    : null)),
      ]),
      if (index == course.lessonItems.length - 1)
        AppButton(
            label: 'mvp.take_quiz'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.pushNamed('quizInstructions',
                pathParameters: {'id': courseId})),
    ]);
  }
}
