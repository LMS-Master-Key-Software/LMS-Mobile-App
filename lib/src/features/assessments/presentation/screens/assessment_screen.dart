import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../learning/presentation/widgets/medical_ui.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/entities/assessment_attempt.dart';
import '../bloc/assessment_run_cubit.dart';
import '../bloc/assessment_run_state.dart';
import '../widgets/assessment_countdown.dart';
import '../widgets/assessment_error_view.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({
    super.key,
    required this.assessmentId,
    this.levelId,
  });

  final String assessmentId;

  /// The level this assessment belongs to, handed down by the level tree.
  ///
  /// `GET /v1/assessments/{assessment}` does not return `level_id` yet, so
  /// every caller that already knows the level passes it as a query
  /// parameter. Without it the result screen cannot re-read the pin, and the
  /// completion screen can never trigger. The payload is still preferred
  /// once the server starts sending it.
  final String? levelId;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen>
    with WidgetsBindingObserver {
  bool _navigatedToResult = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<AssessmentRunCubit>().load());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(context.read<AssessmentRunCubit>().checkExpiry());
    }
  }

  void _openResult(AssessmentRunState state) {
    final attemptId = state.submittedAttemptId;
    if (attemptId == null || _navigatedToResult) return;
    _navigatedToResult = true;
    context.pushReplacementNamed(
      'candidateAssessmentResult',
      pathParameters: {
        'assessment': widget.assessmentId,
        'attempt': attemptId,
      },
      // Carried so the result screen can re-read the level pin after a pass.
      queryParameters: _levelQuery(_resolveLevelId(state.assessmentData)),
    );
  }

  /// The server's own answer wins; the route parameter is the fallback.
  String? _resolveLevelId(CandidateAssessment? data) {
    final fromPayload = data?.levelId;
    if (fromPayload != null && fromPayload.isNotEmpty) return fromPayload;
    return widget.levelId;
  }

  static Map<String, String> _levelQuery(String? levelId) =>
      levelId == null || levelId.isEmpty ? const {} : {'level': levelId};

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AssessmentRunCubit>();
    return BlocConsumer<AssessmentRunCubit, AssessmentRunState>(
      listenWhen: (previous, current) =>
          current.submittedAttemptId != null ||
          (current.actionFailure != null &&
              current.actionFailure != previous.actionFailure),
      listener: (context, state) {
        if (state.submittedAttemptId != null) {
          _openResult(state);
          return;
        }
        final failure = state.actionFailure;
        if (failure != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(assessmentFailureMessage(failure))),
            );
        }
      },
      builder: (context, state) {
        final attempt = state.attemptData;
        if (attempt != null && !attempt.isSubmitted) {
          return _AttemptView(
            assessment: state.assessmentData,
            attempt: attempt,
            answers: state.answers,
            savingQuestionIds: state.savingQuestionIds,
            submitting: state.submitting,
            expired: state.expired,
            onSelect: cubit.selectOption,
            onSubmit: cubit.submit,
            onExpired: () => unawaited(cubit.checkExpiry()),
          );
        }
        return switch (state.assessment) {
          RequestInitial() || RequestLoading() => MedicalScreen(
              title: 'assessment.title'.tr(),
              children: const [MedicalListSkeleton(items: 3)],
            ),
          RequestFailure(:final failure) => MedicalScreen(
              title: 'assessment.title'.tr(),
              children: [
                AssessmentErrorView(
                  failure: failure,
                  onRetry: () => unawaited(cubit.load()),
                ),
              ],
            ),
          RequestSuccess(:final data) => _AssessmentOverview(
              assessment: data,
              starting: state.starting,
              actionFailure: state.actionFailure,
              onStart: () => unawaited(cubit.start()),
              onOpenResult: (attemptId) => context.pushNamed(
                'candidateAssessmentResult',
                pathParameters: {
                  'assessment': widget.assessmentId,
                  'attempt': attemptId,
                },
                queryParameters: _levelQuery(_resolveLevelId(data)),
              ),
            ),
        };
      },
    );
  }
}

class _AssessmentOverview extends StatelessWidget {
  const _AssessmentOverview({
    required this.assessment,
    required this.starting,
    required this.actionFailure,
    required this.onStart,
    required this.onOpenResult,
  });

  final CandidateAssessment assessment;
  final bool starting;
  final Failure? actionFailure;
  final VoidCallback onStart;
  final ValueChanged<String> onOpenResult;

  bool get _blocked =>
      assessment.canStart != true ||
      (assessment.attemptsRemaining != null &&
          assessment.attemptsRemaining! <= 0);

  @override
  Widget build(BuildContext context) {
    final typeLabel = switch (assessment.type) {
      AssessmentType.lectureQuiz => 'assessment.typeLectureQuiz'.tr(),
      AssessmentType.moduleExam => 'assessment.typeModuleExam'.tr(),
      AssessmentType.levelFinal => 'assessment.typeLevelFinal'.tr(),
      AssessmentType.unknown => 'assessment.title'.tr(),
    };
    return MedicalScreen(
      title: assessment.title,
      children: [
        _AssessmentHero(assessment: assessment, typeLabel: typeLabel),
        if (assessment.description != null)
          MedicalPanel(
            child: Text(
              assessment.description!,
              style: context.textTheme.bodyMedium,
            ),
          ),
        MedicalPanel(
          child: Column(
            children: [
              if (assessment.questionCount != null)
                _Fact(
                  label: 'dental.examQuestions'.tr(),
                  value: '${assessment.questionCount}',
                ),
              if (assessment.passScore != null)
                _Fact(
                  label: 'dental.examPassScore'.tr(),
                  value: '${_formatPercentage(assessment.passScore!)}%',
                ),
              _Fact(
                label: 'dental.examTimeLimit'.tr(),
                value: assessment.durationMinutes == null
                    ? 'assessment.untimed'.tr()
                    : '${assessment.durationMinutes} '
                        '${'dental.examMinutes'.tr()}',
              ),
              _Fact(
                label: 'dental.examAttempts'.tr(),
                value: _attemptsLabel(assessment),
              ),
            ],
          ),
        ),
        if (assessment.instructions != null)
          MedicalPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'assessment.instructions'.tr(),
                  style: context.textTheme.titleSmall,
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  assessment.instructions!,
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        if (actionFailure != null)
          MedicalPanel(child: Text(assessmentFailureMessage(actionFailure!))),
        if (assessment.lastAttemptId != null)
          AppButton(
            label: 'assessment.viewLastResult'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => onOpenResult(assessment.lastAttemptId!),
          ),
        if (_blocked)
          MedicalEmpty(
            icon: Icons.lock_clock_outlined,
            title: 'dental.examNotEligible'.tr(),
            message:
                assessment.unavailableReason ?? 'assessment.notEligible'.tr(),
          )
        else
          AppButton(
            label: 'assessment.start'.tr(),
            isLoading: starting,
            onPressed: starting ? null : onStart,
          ),
        Text(
          'assessment.authorizationNotice'.tr(),
          textAlign: TextAlign.center,
          style: context.textTheme.bodySmall,
        ),
      ],
    );
  }

  String _attemptsLabel(CandidateAssessment assessment) {
    final remaining = assessment.attemptsRemaining;
    if (remaining != null) return '$remaining';
    final used = assessment.attemptsUsed;
    if (used != null) return '$used';
    return 'assessment.managedByEnrollment'.tr();
  }
}

class _AssessmentHero extends StatelessWidget {
  const _AssessmentHero({required this.assessment, required this.typeLabel});

  final CandidateAssessment assessment;
  final String typeLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer.withValues(alpha: 0.35),
        borderRadius: AppBorders.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            switch (assessment.type) {
              AssessmentType.lectureQuiz => Icons.quiz_outlined,
              AssessmentType.moduleExam => Icons.assignment_outlined,
              AssessmentType.levelFinal => Icons.workspace_premium_outlined,
              AssessmentType.unknown => Icons.fact_check_outlined,
            },
            color: context.colors.primary,
            size: AppSpacing.xl,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            typeLabel,
            style: context.textTheme.labelLarge?.copyWith(
              color: context.colors.primary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            assessment.title,
            style: context.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
            Text(value, style: context.textTheme.titleSmall),
          ],
        ),
      );
}

class _AttemptView extends StatefulWidget {
  const _AttemptView({
    required this.assessment,
    required this.attempt,
    required this.answers,
    required this.savingQuestionIds,
    required this.submitting,
    required this.expired,
    required this.onSelect,
    required this.onSubmit,
    required this.onExpired,
  });

  final CandidateAssessment? assessment;
  final AssessmentAttempt attempt;
  final Map<int, int> answers;
  final Set<int> savingQuestionIds;
  final bool submitting;
  final bool expired;
  final void Function({
    required AssessmentQuestion question,
    required int optionId,
  }) onSelect;
  final Future<bool> Function({bool automatic}) onSubmit;
  final VoidCallback onExpired;

  @override
  State<_AttemptView> createState() => _AttemptViewState();
}

class _AttemptViewState extends State<_AttemptView> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final unanswered = widget.attempt.questions.length - widget.answers.length;
    final confirmed = await showAppContentDialog<bool>(
      context,
      title: 'assessment.submitConfirmTitle'.tr(),
      child: Text(
        unanswered > 0
            ? 'assessment.submitWithUnanswered'.tr(args: ['$unanswered'])
            : 'assessment.submitConfirmBody'.tr(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('dental.cancel'.tr()),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('assessment.submit'.tr()),
        ),
      ],
    );
    if (confirmed ?? false) await widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.attempt.questions;
    final title = widget.assessment?.title ?? 'assessment.title'.tr();
    if (questions.isEmpty) {
      return MedicalScreen(
        title: title,
        children: [
          MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'assessment.unavailable'.tr(),
            message: 'assessment.noQuestions'.tr(),
          ),
        ],
      );
    }
    final last = _index == questions.length - 1;
    return Scaffold(
      appBar: AppTopBar(title: title),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.md,
                AppSpacing.pagePadding,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_index + 1} / ${questions.length}',
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                  if (widget.attempt.expiresAt != null)
                    AssessmentCountdown(
                      expiresAt: widget.attempt.expiresAt!,
                      onExpired: widget.onExpired,
                    )
                  else
                    Text(
                      'assessment.untimed'.tr(),
                      style: context.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
              ),
              child: AppProgressBar(
                value: questions.isEmpty
                    ? 0
                    : widget.answers.length / questions.length,
              ),
            ),
            if (widget.expired)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  AppSpacing.sm,
                  AppSpacing.pagePadding,
                  0,
                ),
                child: _Notice(text: 'assessment.timeExpired'.tr()),
              ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: questions.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) {
                  final item = questions[index];
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(AppSpacing.pagePadding),
                    child: MedicalPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ${item.prompt}',
                            style: context.textTheme.titleMedium,
                          ),
                          SizedBox(height: AppSpacing.md),
                          for (final option in item.options)
                            Padding(
                              padding: EdgeInsets.only(bottom: AppSpacing.sm),
                              child: _OptionTile(
                                label: option.label,
                                selected: widget.answers[item.questionId] ==
                                    option.id,
                                enabled: !widget.expired && !widget.submitting,
                                onTap: () => widget.onSelect(
                                  question: item,
                                  optionId: option.id,
                                ),
                              ),
                            ),
                          if (widget.savingQuestionIds
                              .contains(item.questionId))
                            Row(
                              children: [
                                SizedBox(
                                  width: AppSpacing.md,
                                  height: AppSpacing.md,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: AppSpacing.xs),
                                Text(
                                  'assessment.savingAnswer'.tr(),
                                  style: context.textTheme.bodySmall,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.pagePadding),
              child: Row(
                children: [
                  if (_index > 0)
                    Expanded(
                      child: AppButton(
                        label: 'mvp.previous'.tr(),
                        variant: ButtonVariant.outline,
                        onPressed: () => _controller.previousPage(
                          duration: AppDurations.normal,
                          curve: AppCurves.standard,
                        ),
                      ),
                    ),
                  if (_index > 0) SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: last ? 'assessment.submit'.tr() : 'mvp.next'.tr(),
                      isLoading: widget.submitting,
                      onPressed: widget.submitting
                          ? null
                          : last
                              ? _submit
                              : () => _controller.nextPage(
                                    duration: AppDurations.normal,
                                    curve: AppCurves.standard,
                                  ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                'assessment.answeredCount'.tr(
                    args: ['${widget.answers.length}', '${questions.length}']),
                style: context.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primaryContainer.withValues(alpha: 0.45)
          : colors.surfaceContainerLowest,
      borderRadius: AppBorders.card,
      child: InkWell(
        borderRadius: AppBorders.card,
        onTap: enabled ? onTap : null,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppBorders.card,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? colors.primary : colors.outline,
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.colors.errorContainer,
          borderRadius: AppBorders.card,
        ),
        child: Text(
          text,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.onErrorContainer,
          ),
        ),
      );
}

String _formatPercentage(double value) {
  final fixed = value.toStringAsFixed(2);
  return fixed.endsWith('.00') ? fixed.substring(0, fixed.length - 3) : fixed;
}
