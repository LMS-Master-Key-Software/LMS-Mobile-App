import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/features/study/presentation/bloc/study_cubit.dart';
import 'course_extensions_screen.dart';

class CourseAnnouncementsScreen extends StatelessWidget {
  const CourseAnnouncementsScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = studyCourse(context, courseId);
    return MedicalScreen(title: 'wave.announcements'.tr(), children: [
      if (course == null)
        Text('mvp.unavailable'.tr())
      else ...[
        Text(course.title, style: context.textTheme.titleLarge),
        MedicalEmpty(
            icon: Icons.campaign_outlined,
            title: 'wave.noAnnouncements'.tr(),
            message: 'wave.announcementsHint'.tr()),
      ],
    ]);
  }
}

class CourseDiscussionScreen extends StatelessWidget {
  const CourseDiscussionScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = studyCourse(context, courseId);
    final posts = context.watch<StudyCubit>().state.discussions[courseId] ?? [];
    return MedicalScreen(title: 'wave.discussion'.tr(), children: [
      if (course == null)
        Text('mvp.unavailable'.tr())
      else ...[
        Text('wave.discussionNotice'.tr()),
        AppButton(
            label: 'wave.askQuestion'.tr(),
            onPressed: () => context
                .pushNamed('askInstructor', pathParameters: {'id': courseId})),
        if (posts.isEmpty)
          MedicalEmpty(
              icon: Icons.forum_outlined,
              title: 'wave.noDiscussion'.tr(),
              message: 'wave.discussionHint'.tr()),
        for (final post in posts)
          MedicalPanel(
              child: AppListTile(
                  title: post,
                  subtitle: 'wave.localDraft'.tr(),
                  leading: const Icon(Icons.question_answer_outlined))),
      ],
    ]);
  }
}

class AskInstructorScreen extends StatefulWidget {
  const AskInstructorScreen({super.key, required this.courseId});
  final String courseId;
  @override
  State<AskInstructorScreen> createState() => _AskInstructorScreenState();
}

class _AskInstructorScreenState extends State<AskInstructorScreen> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'wave.askQuestion'.tr(), children: [
        Text('wave.askNotice'.tr()),
        TextField(
            controller: controller,
            maxLines: 6,
            decoration: InputDecoration(
                labelText: 'wave.yourQuestion'.tr(),
                border: const OutlineInputBorder())),
        AppButton(
            label: 'wave.saveDraft'.tr(),
            onPressed: () {
              if (controller.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('wave.enterQuestion'.tr())));
                return;
              }
              context
                  .read<StudyCubit>()
                  .askQuestion(widget.courseId, controller.text);
              context.pop();
            }),
      ]);
}

class ReminderPreferencesScreen extends StatelessWidget {
  const ReminderPreferencesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyCubit>().state;
    return MedicalScreen(title: 'wave.reminderPreferences'.tr(), children: [
      MedicalPanel(
          child: SwitchListTile(
              title: Text('wave.studyReminders'.tr()),
              subtitle: Text('wave.localOnly'.tr()),
              value: state.reminders,
              onChanged: context.read<StudyCubit>().setReminders)),
      AppButton(
          label: 'wave.schedule'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('studySchedule')),
    ]);
  }
}

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final controller = TextEditingController();
  bool submitted = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'wave.feedback'.tr(), children: [
        if (submitted)
          MedicalEmpty(
              icon: Icons.check_circle_outline,
              title: 'wave.feedbackSaved'.tr(),
              message: 'wave.feedbackLocal'.tr())
        else ...[
          Text('wave.feedbackHint'.tr()),
          TextField(
              controller: controller,
              maxLines: 6,
              decoration: InputDecoration(
                  labelText: 'wave.feedback'.tr(),
                  border: const OutlineInputBorder())),
          AppButton(
              label: 'wave.submitFeedback'.tr(),
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('wave.enterFeedback'.tr())));
                } else {
                  setState(() => submitted = true);
                }
              }),
        ],
      ]);
}
