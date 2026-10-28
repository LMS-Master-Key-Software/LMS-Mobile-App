import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/features/study/presentation/bloc/study_cubit.dart';
import 'course_extensions_screen.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final courses = context.read<CourseBloc>().state.courses;
    final learning = context.watch<LearningBloc>().state;
    final study = context.watch<StudyCubit>().state;
    final enrolled = courses.where((course) => learning.hasAccess(course.id));
    final completed = enrolled.fold<int>(
        0, (sum, course) => sum + learning.completedCount(course.id));
    return MedicalScreen(title: 'wave.studentDashboard'.tr(), children: [
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading('wave.weeklyGoal'.tr()),
        SizedBox(height: AppSpacing.sm),
        Text(
            '$completed / ${study.weeklyGoal} ${'wave.lessonsThisWeekDemo'.tr()}'),
        SizedBox(height: AppSpacing.sm),
        LinearProgressIndicator(
            value: (completed / study.weeklyGoal).clamp(0, 1).toDouble()),
        TextButton(
            onPressed: () => context.pushNamed('learningGoals'),
            child: Text('wave.editGoal'.tr())),
      ])),
      MedicalHeading('wave.continueLearning'.tr()),
      if (enrolled.isEmpty)
        MedicalEmpty(
            icon: Icons.school_outlined,
            title: 'mvp.no_enrollments'.tr(),
            message: 'mvp.explore_to_enroll'.tr(),
            action: AppButton(
                label: 'wave.specialties'.tr(),
                onPressed: () => context.pushNamed('specialties'))),
      for (final course in enrolled)
        MedicalPanel(
            child: AppListTile(
                title: course.title,
                subtitle:
                    '${learning.completedCount(course.id)} / ${course.lessonItems.length} ${'medical.lessons'.tr()}',
                leading: const Icon(Icons.play_circle_outline),
                onTap: () => context.pushNamed('curriculum',
                    pathParameters: {'id': course.id}))),
      MedicalHeading('wave.studySpace'.tr()),
      const _HubLink(
          'wave.schedule', Icons.calendar_month_outlined, 'studySchedule'),
      const _HubLink('wave.studyTools', Icons.style_outlined, 'studyTools'),
      const _HubLink(
          'wave.examCenter', Icons.assignment_outlined, 'examCenter'),
      const _HubLink(
          'wave.performance', Icons.insights_outlined, 'performance'),
      const _HubLink(
          'wave.recentCourses', Icons.history_outlined, 'recentCourses'),
      const _HubLink(
          'wave.achievements', Icons.emoji_events_outlined, 'achievements'),
    ]);
  }
}

class _HubLink extends StatelessWidget {
  const _HubLink(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
  @override
  Widget build(BuildContext context) => MedicalPanel(
      child: AppListTile(
          title: label.tr(),
          leading: Icon(icon, color: context.colors.primary),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.pushNamed(route)));
}

class LearningGoalsScreen extends StatelessWidget {
  const LearningGoalsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final goal = context.watch<StudyCubit>().state.weeklyGoal;
    return MedicalScreen(title: 'wave.learningGoals'.tr(), children: [
      MedicalPanel(
          child: Column(children: [
        MedicalHeading('wave.lessonsPerWeek'.tr()),
        SizedBox(height: AppSpacing.md),
        Text('$goal',
            style: context.textTheme.displaySmall
                ?.copyWith(color: context.colors.primary)),
        Slider(
            value: goal.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            label: '$goal',
            onChanged: (value) =>
                context.read<StudyCubit>().setGoal(value.round())),
        Text('wave.goalDemoNotice'.tr()),
      ])),
      AppButton(
          label: 'wave.schedule'.tr(),
          onPressed: () => context.pushNamed('studySchedule')),
    ]);
  }
}

class StudyScheduleScreen extends StatelessWidget {
  const StudyScheduleScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyCubit>().state;
    return MedicalScreen(title: 'wave.schedule'.tr(), children: [
      Text('wave.scheduleHint'.tr()),
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
        for (var day = 1; day <= 7; day++)
          FilterChip(
              label: Text('wave.day$day'.tr()),
              selected: state.studyDays.contains(day),
              onSelected: (_) => context.read<StudyCubit>().toggleDay(day)),
      ]),
      MedicalPanel(
          child: AppListTile(
              title: 'wave.reminders'.tr(),
              subtitle: state.reminders
                  ? 'wave.remindersOn'.tr()
                  : 'wave.remindersOff'.tr(),
              trailing: Switch(
                  value: state.reminders,
                  onChanged: context.read<StudyCubit>().setReminders))),
      MedicalHeading('wave.upNext'.tr()),
      ..._upcoming(context),
    ]);
  }

  List<Widget> _upcoming(BuildContext context) {
    final courses = context.read<CourseBloc>().state.courses;
    final learning = context.watch<LearningBloc>().state;
    final upcoming = <Widget>[];
    for (final course in courses.where((item) => learning.hasAccess(item.id))) {
      final index = learning.completedCount(course.id);
      if (index < course.lessonItems.length) {
        upcoming.add(MedicalPanel(
            child: AppListTile(
                title: course.lessonItems[index].title,
                subtitle: course.title,
                leading: const Icon(Icons.play_circle_outline),
                onTap: () => context.pushNamed('lesson', pathParameters: {
                      'id': course.id,
                      'lesson': '${index + 1}'
                    }))));
      } else if (!learning.quizScores.containsKey(course.id)) {
        upcoming.add(MedicalPanel(
            child: AppListTile(
                title: '${course.title} · ${'wave.exam'.tr()}',
                leading: const Icon(Icons.quiz_outlined),
                onTap: () => context.pushNamed('quizInstructions',
                    pathParameters: {'id': course.id}))));
      }
    }
    if (upcoming.isEmpty) {
      upcoming.add(MedicalEmpty(
          icon: Icons.event_available_outlined,
          title: 'wave.nothingScheduled'.tr(),
          message: 'wave.scheduleEmptyHint'.tr()));
    }
    return upcoming;
  }
}

class RecentCoursesScreen extends StatelessWidget {
  const RecentCoursesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final ids = context.watch<StudyCubit>().state.recentCourses;
    return MedicalScreen(title: 'wave.recentCourses'.tr(), children: [
      if (ids.isEmpty)
        MedicalEmpty(
            icon: Icons.history_outlined,
            title: 'wave.noRecent'.tr(),
            message: 'wave.openCourseHint'.tr()),
      for (final id in ids)
        if (studyCourse(context, id) case final course?)
          MedicalPanel(
              child: AppListTile(
                  title: course.title,
                  subtitle: course.category,
                  leading: const Icon(Icons.history),
                  onTap: () => context
                      .pushNamed('courseDetail', pathParameters: {'id': id}))),
    ]);
  }
}

class ExamCenterScreen extends StatelessWidget {
  const ExamCenterScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final courses = context.read<CourseBloc>().state.courses;
    final learning = context.watch<LearningBloc>().state;
    return MedicalScreen(title: 'wave.examCenter'.tr(), children: [
      Text('wave.examNotice'.tr()),
      MedicalHeading('wave.availableExams'.tr()),
      for (final course in courses.where((item) => learning.hasAccess(item.id)))
        MedicalPanel(
            child: AppListTile(
                title: course.title,
                subtitle: learning.quizScores[course.id] == null
                    ? 'wave.notAttempted'.tr()
                    : '${'wave.latestScore'.tr()}: ${learning.quizScores[course.id]} / 3',
                leading: const Icon(Icons.assignment_outlined),
                onTap: () => context.pushNamed('quizInstructions',
                    pathParameters: {'id': course.id}))),
      if (learning.enrolledIds.isEmpty)
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'wave.noExams'.tr(),
            message: 'wave.enrollToAccess'.tr()),
      MedicalHeading('wave.examHistory'.tr()),
      for (final course
          in courses.where((item) => learning.quizScores.containsKey(item.id)))
        MedicalPanel(
            child: AppListTile(
                title: course.title,
                subtitle: '${learning.quizScores[course.id]} / 3',
                onTap: () => context.pushNamed('examPerformance',
                    pathParameters: {'id': course.id}))),
      if (learning.quizScores.isEmpty) Text('wave.noExamHistory'.tr()),
    ]);
  }
}

class ExamPerformanceScreen extends StatelessWidget {
  const ExamPerformanceScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = studyCourse(context, courseId);
    final learning = context.watch<LearningBloc>().state;
    if (course == null) {
      return MedicalScreen(
          title: 'wave.performance'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final score = learning.quizScores[courseId];
    return MedicalScreen(title: 'wave.performance'.tr(), children: [
      MedicalPanel(
          child: Column(children: [
        MedicalHeading(course.title),
        SizedBox(height: AppSpacing.md),
        Text(score == null ? 'wave.notAttempted'.tr() : '$score / 3',
            style: context.textTheme.headlineMedium
                ?.copyWith(color: context.colors.primary)),
        Text(score == null
            ? 'wave.takeExamHint'.tr()
            : score >= 2
                ? 'wave.strength'.tr()
                : 'wave.needsReview'.tr()),
      ])),
      MedicalHeading('wave.studyRecommendation'.tr()),
      MedicalPanel(
          child: Text(score == null || score < 2
              ? 'wave.reviewSyllabus'.tr()
              : 'wave.keepPracticing'.tr())),
      AppButton(
          label: 'wave.reviewAnswers'.tr(),
          onPressed: score == null
              ? null
              : () => context
                  .pushNamed('quizReview', pathParameters: {'id': courseId})),
      AppButton(
          label: 'wave.practice'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () =>
              context.pushNamed('practice', pathParameters: {'id': courseId})),
    ]);
  }
}

class OverallPerformanceScreen extends StatelessWidget {
  const OverallPerformanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningBloc>().state;
    final study = context.watch<StudyCubit>().state;
    final courses = context.read<CourseBloc>().state.courses;
    return MedicalScreen(title: 'wave.performance'.tr(), children: [
      MedicalPanel(
          child: AppListTile(
              title: 'wave.examsTaken'.tr(),
              subtitle: '${learning.quizScores.length}',
              leading: const Icon(Icons.assignment_turned_in_outlined))),
      MedicalPanel(
          child: AppListTile(
              title: 'wave.practiceSessions'.tr(),
              subtitle: '${study.practiceScores.length}',
              leading: const Icon(Icons.quiz_outlined))),
      MedicalPanel(
          child: AppListTile(
              title: 'wave.flashcardSessions'.tr(),
              subtitle: '${study.flashcardScores.length}',
              leading: const Icon(Icons.style_outlined))),
      MedicalHeading('wave.topicPerformance'.tr()),
      for (final course in courses)
        MedicalPanel(
            child: AppListTile(
                title: course.category,
                subtitle: learning.quizScores[course.id] == null
                    ? 'wave.notAttempted'.tr()
                    : '${learning.quizScores[course.id]} / 3',
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('examPerformance',
                    pathParameters: {'id': course.id}))),
    ]);
  }
}

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningBloc>().state;
    final courses = context.read<CourseBloc>().state.courses;
    final lessons = courses.fold<int>(
        0, (count, course) => count + learning.completedCount(course.id));
    return MedicalScreen(title: 'wave.achievements'.tr(), children: [
      Text('wave.achievementsDemo'.tr()),
      _award(context, 'wave.firstCourse'.tr(), learning.enrolledIds.isNotEmpty),
      _award(context, 'wave.firstLesson'.tr(), lessons > 0),
      _award(context, 'wave.firstExam'.tr(), learning.quizScores.isNotEmpty),
      _award(context, 'wave.courseComplete'.tr(),
          courses.any(learning.certificateEligible)),
    ]);
  }

  Widget _award(BuildContext context, String title, bool earned) =>
      MedicalPanel(
          child: AppListTile(
              title: title,
              subtitle: earned ? 'wave.earned'.tr() : 'wave.locked'.tr(),
              leading: Icon(earned ? Icons.emoji_events : Icons.lock_outline,
                  color: earned
                      ? context.colors.primary
                      : context.colors.onSurfaceVariant)));
}
