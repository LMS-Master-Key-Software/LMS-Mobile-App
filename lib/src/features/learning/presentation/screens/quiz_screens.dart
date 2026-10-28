import 'dart:async';
import 'package:cources/src/imports/imports.dart';
import '../bloc/learning_bloc.dart';
import '../widgets/medical_ui.dart';
import 'learning_screens.dart';

class QuizInstructionsScreen extends StatelessWidget {
  const QuizInstructionsScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = learningCourse(context, courseId);
    final learning = context.watch<LearningBloc>().state;
    if (course == null) {
      return MedicalScreen(
          title: 'mvp.quiz'.tr(),
          children: [Text('mvp.course_unavailable'.tr())]);
    }
    return MedicalScreen(
        title: 'mvp.quiz'.tr(),
        bottom: learning.hasAccess(courseId)
            ? AppButton(
                label: 'mvp.start_quiz'.tr(),
                isFullWidth: true,
                onPressed: () =>
                    context.pushNamed('quiz', pathParameters: {'id': courseId}))
            : null,
        children: [
          MedicalHeading('${course.title} · ${'mvp.quiz'.tr()}'),
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('mvp.quiz_instructions'.tr()),
                SizedBox(height: AppSpacing.md),
                Text(
                    '${context.read<LearningBloc>().questionsFor(courseId).length} ${'mvp.questions'.tr()} · 05:00 · ${'mvp.pass_mark'.tr()}'),
              ])),
          if (!learning.hasAccess(courseId))
            MedicalEmpty(
                icon: Icons.lock_outline,
                title: 'mvp.locked_course'.tr(),
                message: 'mvp.enroll_to_access'.tr()),
        ]);
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.courseId});
  final String courseId;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<int> answers;
  int current = 0;
  int remaining = 300;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    final count =
        context.read<LearningBloc>().questionsFor(widget.courseId).length;
    answers = List.filled(count, -1);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (remaining <= 1) {
        _submit();
      } else {
        setState(() => remaining--);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _submit() {
    timer?.cancel();
    context
        .read<LearningBloc>()
        .add(QuizSubmitted(widget.courseId, List.of(answers)));
    context.pushReplacementNamed('quizResult',
        pathParameters: {'id': widget.courseId});
  }

  Future<void> _confirm() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: Text('mvp.submit_quiz'.tr()),
              content: Text('mvp.submit_confirmation'.tr()),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text('mvp.cancel'.tr())),
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text('mvp.submit'.tr()))
              ],
            ));
    if ((confirmed ?? false) && mounted) _submit();
  }

  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningBloc>().state;
    if (!learning.hasAccess(widget.courseId)) {
      return MedicalScreen(title: 'mvp.quiz'.tr(), children: [
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'mvp.locked_course'.tr(),
            message: 'mvp.enroll_to_access'.tr())
      ]);
    }
    final questions =
        context.read<LearningBloc>().questionsFor(widget.courseId);
    if (questions.isEmpty) {
      return MedicalScreen(title: 'mvp.quiz'.tr(), children: [
        MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'mvp.unavailable'.tr(),
            message: 'mvp.quiz_unavailable'.tr())
      ]);
    }
    final question = questions[current];
    return MedicalScreen(title: 'mvp.quiz'.tr(), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${current + 1}/${questions.length}'),
        Text(
            '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}',
            style: context.textTheme.titleMedium
                ?.copyWith(color: context.colors.primary))
      ]),
      LinearProgressIndicator(value: (current + 1) / questions.length),
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading(question.prompt),
        SizedBox(height: AppSpacing.md),
        for (var index = 0; index < question.options.length; index++)
          ListTile(
            title: Text(question.options[index]),
            leading: Icon(
                answers[current] == index
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: context.colors.primary),
            onTap: () => setState(() => answers[current] = index),
          ),
      ])),
      Wrap(spacing: AppSpacing.sm, children: [
        for (var i = 0; i < questions.length; i++)
          ChoiceChip(
              label: Text('${i + 1}'),
              selected: current == i,
              onSelected: (_) => setState(() => current = i))
      ]),
      Row(children: [
        Expanded(
            child: AppButton(
                label: 'mvp.previous'.tr(),
                variant: ButtonVariant.outline,
                onPressed:
                    current > 0 ? () => setState(() => current--) : null)),
        SizedBox(width: AppSpacing.sm),
        Expanded(
            child: AppButton(
                label: current == questions.length - 1
                    ? 'mvp.submit'.tr()
                    : 'mvp.next'.tr(),
                onPressed: current == questions.length - 1
                    ? _confirm
                    : () => setState(() => current++))),
      ]),
    ]);
  }
}

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final score =
        context.select((LearningBloc bloc) => bloc.state.quizScores[courseId]);
    if (score == null) {
      return MedicalScreen(title: 'mvp.results'.tr(), children: [
        MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'mvp.no_result'.tr(),
            message: 'mvp.take_quiz_first'.tr())
      ]);
    }
    final passed = score >= 2;
    return MedicalScreen(title: 'mvp.results'.tr(), children: [
      MedicalEmpty(
          icon: passed ? Icons.emoji_events_outlined : Icons.refresh_outlined,
          title: passed ? 'mvp.passed'.tr() : 'mvp.try_again'.tr(),
          message:
              '$score/3 · ${passed ? 'mvp.pass_message'.tr() : 'mvp.fail_message'.tr()}'),
      AppButton(
          label: 'mvp.review_answers'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context
              .pushNamed('quizReview', pathParameters: {'id': courseId})),
      AppButton(
          label: 'mvp.retry_quiz'.tr(),
          isFullWidth: true,
          onPressed: () => context
              .pushReplacementNamed('quiz', pathParameters: {'id': courseId})),
      AppButton(
          label: 'mvp.certificate'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context
              .pushNamed('certificate', pathParameters: {'id': courseId})),
    ]);
  }
}

class QuizReviewScreen extends StatelessWidget {
  const QuizReviewScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final questions = context.read<LearningBloc>().questionsFor(courseId);
    final answers = context.read<LearningBloc>().state.quizAnswers[courseId];
    return MedicalScreen(title: 'mvp.review_answers'.tr(), children: [
      Text('mvp.review_note'.tr(), style: context.textTheme.bodySmall),
      for (var index = 0; index < questions.length; index++)
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading('${index + 1}. ${questions[index].prompt}'),
          SizedBox(height: AppSpacing.sm),
          Text(
              '${'mvp.correct_answer'.tr()}: ${questions[index].options[questions[index].correctIndex]}',
              style: TextStyle(color: context.appColors.success)),
          if (answers != null && index < answers.length)
            Text(answers[index] < 0
                ? 'mvp.unanswered'.tr()
                : '${'mvp.your_answer'.tr()}: ${questions[index].options[answers[index]]}'),
          SizedBox(height: AppSpacing.sm),
          Text(questions[index].explanation),
        ])),
    ]);
  }
}
