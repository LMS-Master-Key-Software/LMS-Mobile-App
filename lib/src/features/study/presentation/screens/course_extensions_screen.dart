import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/courses/domain/entities/medical_course.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/features/study/presentation/bloc/study_cubit.dart';

MedicalCourse? studyCourse(BuildContext context, String id) => context
    .read<CourseBloc>()
    .state
    .courses
    .where((course) => course.id == id)
    .firstOrNull;

class SpecialtyExploreScreen extends StatelessWidget {
  const SpecialtyExploreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final courses = context.watch<CourseBloc>().state.courses;
    final categories = courses.map((course) => course.category).toSet();
    return MedicalScreen(title: 'wave.specialties'.tr(), children: [
      Text('wave.specialtiesIntro'.tr()),
      for (final category in categories)
        MedicalPanel(
            child: AppListTile(
          title: category,
          subtitle:
              '${courses.where((course) => course.category == category).length} ${'wave.courses'.tr()}',
          leading: Icon(Icons.medical_services_outlined,
              color: context.colors.primary),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.pushNamed('specialtyOverview',
              pathParameters: {'category': category}),
        )),
    ]);
  }
}

class SpecialtyOverviewScreen extends StatelessWidget {
  const SpecialtyOverviewScreen({super.key, required this.category});
  final String category;
  @override
  Widget build(BuildContext context) {
    final courses = context
        .watch<CourseBloc>()
        .state
        .courses
        .where((course) => course.category == category)
        .toList();
    return MedicalScreen(title: category, children: [
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading('wave.exploreSpecialty'.tr()),
        SizedBox(height: AppSpacing.sm),
        Text('wave.specialtyDescription'.tr()),
      ])),
      MedicalHeading('wave.availableCourses'.tr()),
      if (courses.isEmpty)
        MedicalEmpty(
            icon: Icons.search_off,
            title: 'wave.noCourses'.tr(),
            message: 'wave.noCoursesHint'.tr()),
      for (final course in courses)
        MedicalPanel(
            child: AppListTile(
          title: course.title,
          subtitle:
              '${course.lessons} ${'medical.lessons'.tr()} · ${course.duration}',
          leading:
              Icon(Icons.menu_book_outlined, color: context.colors.primary),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context
              .pushNamed('courseDetail', pathParameters: {'id': course.id}),
        )),
    ]);
  }
}

class InstructorProfileScreen extends StatelessWidget {
  const InstructorProfileScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = studyCourse(context, courseId);
    if (course == null) {
      return MedicalScreen(
          title: 'wave.instructor'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final otherCourses = context.read<CourseBloc>().state.courses.where(
        (item) => item.instructor == course.instructor && item.id != courseId);
    return MedicalScreen(title: 'wave.instructor'.tr(), children: [
      MedicalPanel(
          child: Column(children: [
        CircleAvatar(
            radius: AppSpacing.xl,
            child: Text(course.instructor.split(' ').last[0])),
        SizedBox(height: AppSpacing.md),
        MedicalHeading(course.instructor),
        Text('mvp.medical_educator_demo'.tr()),
        SizedBox(height: AppSpacing.md),
        Text('wave.instructorBio'.tr(), textAlign: TextAlign.center),
      ])),
      MedicalHeading('wave.instructorCourses'.tr()),
      MedicalPanel(
          child: AppListTile(
        title: course.title,
        leading: const Icon(Icons.school_outlined),
        onTap: () => context
            .pushNamed('courseDetail', pathParameters: {'id': course.id}),
      )),
      for (final item in otherCourses)
        MedicalPanel(
            child: AppListTile(
                title: item.title,
                onTap: () => context.pushNamed('courseDetail',
                    pathParameters: {'id': item.id}))),
      if (otherCourses.isEmpty) Text('wave.noOtherCourses'.tr()),
    ]);
  }
}

class DetailedSyllabusScreen extends StatelessWidget {
  const DetailedSyllabusScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = studyCourse(context, courseId);
    if (course == null) {
      return MedicalScreen(
          title: 'wave.syllabus'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final learning = context.watch<LearningBloc>().state;
    return MedicalScreen(title: 'wave.syllabus'.tr(), children: [
      Text(course.title, style: context.textTheme.titleLarge),
      for (var index = 0; index < course.lessonItems.length; index++)
        MedicalPanel(
            child: AppListTile(
          title: course.lessonItems[index].title,
          subtitle:
              '${course.lessonItems[index].minutes} ${'mvp.minutes'.tr()} · ${course.lessonItems[index].summary}',
          leading: Icon(learning.lessonUnlocked(courseId, index)
              ? Icons.play_circle_outline
              : Icons.lock_outline),
          onTap: () => context.pushNamed(
              learning.hasAccess(courseId) ? 'lesson' : 'checkout',
              pathParameters: learning.hasAccess(courseId)
                  ? {'id': courseId, 'lesson': '${index + 1}'}
                  : {'id': courseId}),
        )),
    ]);
  }
}

class CourseResourcesScreen extends StatelessWidget {
  const CourseResourcesScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = studyCourse(context, courseId);
    if (course == null) {
      return MedicalScreen(
          title: 'wave.resources'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final resources =
        course.lessonItems.indexed.where((entry) => entry.$2.resource != null);
    return MedicalScreen(title: 'wave.resources'.tr(), children: [
      Text('wave.resourcesNotice'.tr()),
      for (final (index, lesson) in resources)
        MedicalPanel(
            child: AppListTile(
          title: lesson.resource!,
          subtitle: lesson.title,
          leading: const Icon(Icons.description_outlined),
          onTap: () => context.pushNamed('lesson',
              pathParameters: {'id': courseId, 'lesson': '${index + 1}'}),
        )),
      if (resources.isEmpty)
        MedicalEmpty(
            icon: Icons.folder_off_outlined,
            title: 'wave.noResources'.tr(),
            message: 'wave.resourcesNotice'.tr()),
    ]);
  }
}

class LessonNotesScreen extends StatefulWidget {
  const LessonNotesScreen(
      {super.key, required this.courseId, required this.lesson});
  final String courseId;
  final int lesson;
  @override
  State<LessonNotesScreen> createState() => _LessonNotesScreenState();
}

class _LessonNotesScreenState extends State<LessonNotesScreen> {
  late final TextEditingController controller;
  @override
  void initState() {
    super.initState();
    controller = TextEditingController(
        text: context
                .read<StudyCubit>()
                .state
                .notes['${widget.courseId}:${widget.lesson}'] ??
            '');
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final course = studyCourse(context, widget.courseId);
    final index = widget.lesson - 1;
    if (course == null || index < 0 || index >= course.lessonItems.length) {
      return MedicalScreen(
          title: 'wave.lessonNotes'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    return MedicalScreen(title: 'wave.lessonNotes'.tr(), children: [
      Text(course.lessonItems[index].title,
          style: context.textTheme.titleLarge),
      Text('wave.notesHint'.tr()),
      TextField(
          controller: controller,
          maxLines: 8,
          decoration: InputDecoration(
              hintText: 'wave.writeNote'.tr(),
              border: const OutlineInputBorder())),
      AppButton(
          label: 'wave.saveNote'.tr(),
          onPressed: () {
            context
                .read<StudyCubit>()
                .saveNote(widget.courseId, widget.lesson, controller.text);
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('wave.noteSaved'.tr())));
          }),
    ]);
  }
}

class BookmarkedLessonsScreen extends StatelessWidget {
  const BookmarkedLessonsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final ids = context.watch<StudyCubit>().state.bookmarkedLessons;
    final courses = context.read<CourseBloc>().state.courses;
    return MedicalScreen(title: 'wave.bookmarkedLessons'.tr(), children: [
      if (ids.isEmpty)
        MedicalEmpty(
            icon: Icons.bookmark_border,
            title: 'wave.noBookmarks'.tr(),
            message: 'wave.bookmarkHint'.tr()),
      for (final id in ids)
        if (id.split(':').length == 2)
          Builder(builder: (context) {
            final parts = id.split(':');
            final course =
                courses.where((item) => item.id == parts[0]).firstOrNull;
            final index = (int.tryParse(parts[1]) ?? 0) - 1;
            if (course == null ||
                index < 0 ||
                index >= course.lessonItems.length) {
              return const SizedBox.shrink();
            }
            return MedicalPanel(
                child: AppListTile(
              title: course.lessonItems[index].title,
              subtitle: course.title,
              leading: const Icon(Icons.bookmark),
              onTap: () => context.pushNamed('lesson',
                  pathParameters: {'id': course.id, 'lesson': '${index + 1}'}),
            ));
          }),
    ]);
  }
}
