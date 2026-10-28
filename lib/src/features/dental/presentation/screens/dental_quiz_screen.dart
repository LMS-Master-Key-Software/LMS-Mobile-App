import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../domain/dental_catalog.dart';
import '../../domain/dental_questions.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/candidate_api_cubit.dart';
import '../widgets/dental_access_gate.dart';
import '../../../../services/api/api_runtime.dart';
import '../../../../services/api/api_dto.dart';

class DentalQuizScreen extends StatefulWidget {
  const DentalQuizScreen(
      {super.key, required this.moduleId, required this.lectureId});
  final String moduleId;
  final String lectureId;
  @override
  State<DentalQuizScreen> createState() => _DentalQuizScreenState();
}

class _DentalQuizScreenState extends State<DentalQuizScreen> {
  int current = 0;
  final Map<int, int> answers = {};
  bool started = false;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalQuiz(
          courseId: widget.moduleId, lectureId: widget.lectureId);
    }
    final module = DentalCatalog.module(widget.moduleId);
    final lecture = DentalCatalog.lecture(widget.moduleId, widget.lectureId);
    if (module == null || lecture == null) {
      return MedicalScreen(
          title: 'dental.lectureQuiz'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final questions = DentalQuestions.forLecture(widget.lectureId);
    final attempts =
        context.watch<CandidateCubit>().state.quizAttempts[widget.lectureId] ??
            [];
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: 'dental.lectureQuiz'.tr(), children: [
          if (!started) ...[
            MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  MedicalHeading(lecture.title),
                  Text('dental.quizDemoNotice'.tr()),
                  Text('${questions.length} ${'dental.questions'.tr()}'),
                  Text(
                      '${'dental.demoPassMark'.tr()}: ${DentalQuestions.demoPassMark} / ${questions.length}'),
                ])),
            AppButton(
                label: 'dental.startQuiz'.tr(),
                onPressed: () => setState(() => started = true)),
            MedicalHeading('dental.attemptHistory'.tr()),
            if (attempts.isEmpty) Text('dental.noAttempts'.tr()),
            for (final (index, score) in attempts.indexed)
              MedicalPanel(
                  child: AppListTile(
                      title: '${'dental.attempt'.tr()} ${index + 1}',
                      subtitle: '$score / ${questions.length}')),
          ] else ...[
            Text('${current + 1} / ${questions.length}',
                style: context.textTheme.titleMedium),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var index = 0; index < questions.length; index++)
                  AppChip(
                    key: Key('quiz-question-${index + 1}'),
                    label: '${index + 1}',
                    selected: current == index,
                    avatar: answers.containsKey(index)
                        ? Icon(Icons.check,
                            size: AppSpacing.md,
                            color: context.appColors.success)
                        : null,
                    onSelected: (_) => setState(() => current = index),
                  ),
              ],
            ),
            MedicalPanel(child: MedicalHeading(questions[current].prompt)),
            for (final (index, option) in questions[current].options.indexed)
              MedicalPanel(
                  child: AppListTile(
                      title: option,
                      leading: Icon(
                          answers[current] == index
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: context.colors.primary),
                      onTap: () => setState(() => answers[current] = index))),
            Row(children: [
              if (current > 0)
                Expanded(
                    child: AppButton(
                        label: 'mvp.previous'.tr(),
                        variant: ButtonVariant.outline,
                        onPressed: () => setState(() => current--))),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                  child: AppButton(
                      label: current == questions.length - 1
                          ? 'dental.submit'.tr()
                          : 'mvp.next'.tr(),
                      onPressed: () async {
                        if (current < questions.length - 1) {
                          setState(() => current++);
                          return;
                        }
                        if (answers.length < questions.length) {
                          final firstUnanswered = List<int>.generate(
                                  questions.length, (index) => index)
                              .firstWhere(
                                  (index) => !answers.containsKey(index));
                          setState(() => current = firstUnanswered);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('dental.unansweredWarning'.tr())));
                          return;
                        }
                        final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                                    title: Text('dental.submitQuiz'.tr()),
                                    content: Text('dental.submitConfirm'.tr()),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(
                                              dialogContext, false),
                                          child: Text('dental.cancel'.tr())),
                                      TextButton(
                                          onPressed: () => Navigator.pop(
                                              dialogContext, true),
                                          child: Text('dental.submit'.tr())),
                                    ]));
                        if (!context.mounted || confirmed != true) return;
                        final list = List<int>.generate(
                            questions.length, (index) => answers[index]!);
                        context
                            .read<CandidateCubit>()
                            .submitQuiz(widget.lectureId, list);
                        context.pushReplacementNamed('dentalQuizResult',
                            pathParameters: {
                              'module': widget.moduleId,
                              'lecture': widget.lectureId
                            });
                      })),
            ]),
          ],
        ]));
  }
}

class DentalQuizResultScreen extends StatelessWidget {
  const DentalQuizResultScreen(
      {super.key, required this.moduleId, required this.lectureId});
  final String moduleId;
  final String lectureId;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalQuizResult(courseId: moduleId, lectureId: lectureId);
    }
    final module = DentalCatalog.module(moduleId);
    if (module == null || DentalCatalog.lecture(moduleId, lectureId) == null) {
      return MedicalScreen(
          title: 'dental.results'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final state = context.watch<CandidateCubit>().state;
    final attempts = state.quizAttempts[lectureId] ?? [];
    final questions = DentalQuestions.forLecture(lectureId);
    final score = attempts.isEmpty ? null : attempts.last;
    final savedAnswers = state.quizAnswers[lectureId];
    final canReview = savedAnswers != null &&
        savedAnswers.length == questions.length &&
        questions.indexed.every((entry) =>
            savedAnswers[entry.$1] >= 0 &&
            savedAnswers[entry.$1] < entry.$2.options.length);
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: 'dental.results'.tr(), children: [
          MedicalPanel(
              child: Column(children: [
            Icon(
                score != null && score >= DentalQuestions.demoPassMark
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
                color: context.colors.primary,
                size: AppSpacing.xxxl),
            MedicalHeading(score == null
                ? 'dental.noAttempts'.tr()
                : '$score / ${questions.length}'),
            Text(score == null
                ? 'dental.noAttempts'.tr()
                : score >= DentalQuestions.demoPassMark
                    ? 'dental.demoPass'.tr()
                    : 'dental.demoFail'.tr()),
          ])),
          if (score != null) ...[
            MedicalHeading('dental.answerReview'.tr()),
            if (!canReview)
              MedicalEmpty(
                  icon: Icons.info_outline,
                  title: 'dental.answerReviewUnavailable'.tr(),
                  message: 'dental.tryAgain'.tr()),
            if (canReview)
              for (final (index, question) in questions.indexed)
                MedicalPanel(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      MedicalHeading(question.prompt),
                      Text(
                          '${'dental.yourAnswer'.tr()}: ${question.options[savedAnswers[index]]}'),
                      Text(
                          '${'dental.correctAnswer'.tr()}: ${question.options[question.correct]}'),
                      Text(question.explanation),
                    ])),
          ],
          AppButton(
              label: 'dental.retry'.tr(),
              onPressed: () => context.pushReplacementNamed('dentalQuiz',
                  pathParameters: {'module': moduleId, 'lecture': lectureId})),
        ]));
  }
}

class _RemoteDentalQuiz extends StatefulWidget {
  const _RemoteDentalQuiz({required this.courseId, required this.lectureId});
  final String courseId;
  final String lectureId;

  @override
  State<_RemoteDentalQuiz> createState() => _RemoteDentalQuizState();
}

class _RemoteDentalQuizState extends State<_RemoteDentalQuiz> {
  int current = 0;
  final Map<String, String> answers = {};
  bool submitting = false;

  String get key =>
      CandidateApiCubit.lectureKey(widget.courseId, widget.lectureId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<CandidateApiCubit>()
            .loadQuiz(widget.courseId, widget.lectureId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.quizzes[key];
    return MedicalScreen(title: 'dental.lectureQuiz'.tr(), children: [
      switch (request) {
        null ||
        RequestInitial() ||
        RequestLoading() =>
          const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) => _RemoteQuizFailure(
            failure: failure,
            retry: () => context
                .read<CandidateApiCubit>()
                .loadQuiz(widget.courseId, widget.lectureId),
          ),
        RequestSuccess(:final data) when data.items.isEmpty => MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'dental.noAttempts'.tr(),
            message: 'dental.quizUnavailable'.tr(),
          ),
        RequestSuccess(:final data) => _quizContent(data.items),
      },
    ]);
  }

  Widget _quizContent(List<ApiQuizQuestionDto> questions) {
    if (current >= questions.length) current = questions.length - 1;
    final question = questions[current];
    final canSubmit = answers.length == questions.length &&
        questions.every((item) =>
            answers.containsKey(item.id) &&
            item.options.any((option) => option.id == answers[item.id]));
    return Column(children: [
      Text('dental.serverQuizNotice'.tr()),
      Text('${current + 1} / ${questions.length}',
          style: context.textTheme.titleMedium),
      MedicalPanel(child: MedicalHeading(question.prompt)),
      for (final option in question.options)
        MedicalPanel(
            child: AppListTile(
          title: option.label,
          leading: Icon(
              answers[question.id] == option.id
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: context.colors.primary),
          onTap: option.id == null
              ? null
              : () => setState(() => answers[question.id] = option.id!),
        )),
      if (question.options.any((option) => option.id == null))
        MedicalPanel(child: Text('dental.quizOptionIdsMissing'.tr())),
      Row(children: [
        if (current > 0)
          Expanded(
              child: AppButton(
                  label: 'mvp.previous'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () => setState(() => current--))),
        SizedBox(width: AppSpacing.sm),
        Expanded(
            child: AppButton(
                label: current < questions.length - 1
                    ? 'mvp.next'.tr()
                    : 'dental.submit'.tr(),
                isLoading: submitting,
                onPressed: submitting
                    ? null
                    : current < questions.length - 1
                        ? () => setState(() => current++)
                        : canSubmit
                            ? () => _submit()
                            : null)),
      ]),
    ]);
  }

  Future<void> _submit() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: Text('dental.submitQuiz'.tr()),
              content: Text('dental.submitConfirm'.tr()),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text('dental.cancel'.tr())),
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text('dental.submit'.tr())),
              ],
            ));
    if (!mounted || confirmed != true) return;
    setState(() => submitting = true);
    try {
      await context
          .read<CandidateApiCubit>()
          .submitQuiz(widget.courseId, widget.lectureId, answers);
      if (!mounted) return;
      final result = context.read<CandidateApiCubit>().state.quizResults[key];
      if (result case RequestSuccess()) {
        context.pushReplacementNamed('dentalQuizResult', pathParameters: {
          'module': widget.courseId,
          'lecture': widget.lectureId,
        });
      } else if (result case RequestFailure(:final failure)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }
}

class _RemoteDentalQuizResult extends StatelessWidget {
  const _RemoteDentalQuizResult(
      {required this.courseId, required this.lectureId});
  final String courseId;
  final String lectureId;

  @override
  Widget build(BuildContext context) {
    final key = CandidateApiCubit.lectureKey(courseId, lectureId);
    final result = context.watch<CandidateApiCubit>().state.quizResults[key];
    return MedicalScreen(title: 'dental.results'.tr(), children: [
      switch (result) {
        null || RequestInitial() => MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'dental.noAttempts'.tr(),
            message: 'dental.resultUnavailable'.tr(),
          ),
        RequestLoading() => const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) => _RemoteQuizFailure(
            failure: failure,
            retry: () =>
                context.read<CandidateApiCubit>().loadQuiz(courseId, lectureId),
          ),
        RequestSuccess(:final data) => MedicalPanel(
            child: Column(children: [
              Icon(
                  data.passed ? Icons.check_circle_outline : Icons.info_outline,
                  color: context.colors.primary,
                  size: AppSpacing.xxxl),
              MedicalHeading('${data.score} / ${data.total}'),
              Text(data.passed
                  ? 'dental.serverQuizPassed'.tr()
                  : 'dental.serverQuizNotPassed'.tr()),
              Text('${'dental.attempt'.tr()}: ${data.attemptId}'),
            ]),
          ),
      },
      AppButton(
          label: 'dental.retry'.tr(),
          onPressed: () => context.pushReplacementNamed('dentalQuiz',
              pathParameters: {'module': courseId, 'lecture': lectureId})),
    ]);
  }
}

class _RemoteQuizFailure extends StatelessWidget {
  const _RemoteQuizFailure({required this.failure, required this.retry});
  final Failure failure;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => MedicalEmpty(
        icon: failure is ForbiddenFailure
            ? Icons.lock_outline
            : Icons.cloud_off_outlined,
        title: failure is ForbiddenFailure
            ? 'status.forbidden'.tr()
            : 'status.server'.tr(),
        message: failure.message,
        action: AppButton(label: 'status.retry'.tr(), onPressed: retry),
      );
}
