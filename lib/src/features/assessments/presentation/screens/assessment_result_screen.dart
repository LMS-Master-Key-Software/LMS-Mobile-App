import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../dental/presentation/bloc/level_progress_cubit.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../../domain/entities/assessment_result.dart';
import '../bloc/assessment_result_cubit.dart';
import '../widgets/assessment_error_view.dart';

class AssessmentResultScreen extends StatefulWidget {
  const AssessmentResultScreen({
    super.key,
    required this.assessmentId,
    required this.attemptId,
    this.levelId,
  });

  final String assessmentId;
  final String attemptId;

  /// The level this assessment belongs to, when known.
  ///
  /// Required for the completion re-check mandated by the Level Completion
  /// handoff: a passing attempt may be the one that completes the level, and
  /// only `GET /v1/levels/{level}/progress` can say so.
  final String? levelId;

  @override
  State<AssessmentResultScreen> createState() => _AssessmentResultScreenState();
}

class _AssessmentResultScreenState extends State<AssessmentResultScreen> {
  /// Guards against re-checking the level on every rebuild.
  bool _completionChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<AssessmentResultCubit>().load(widget.attemptId));
      }
    });
  }

  /// Mandatory step from the Level Completion handoff.
  ///
  /// After a submitted attempt comes back with `is_passed: true`, the app must
  /// ask the server whether the level is now complete. It never decides that
  /// itself — the API does not even return the requirement list.
  Future<void> _checkLevelCompletion(AssessmentResult result) async {
    final levelId = widget.levelId;
    if (_completionChecked || !result.passed || levelId == null) return;
    _completionChecked = true;

    final progress = await context.read<LevelProgressCubit>().refresh(levelId);
    if (!mounted || progress == null || !progress.isCompleted) return;

    // The server says the level is complete: celebrate, with the server's
    // own `completed_at`. No certificate, no email action, no restart.
    context.pushNamed(
      'levelCompleted',
      pathParameters: {'level': levelId},
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssessmentResultCubit>().state;
    if (state case RequestSuccess(:final data)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_checkLevelCompletion(data));
      });
    }
    return MedicalScreen(
      title: 'assessment.result'.tr(),
      children: [
        switch (state) {
          RequestInitial() ||
          RequestLoading() =>
            const MedicalListSkeleton(items: 2),
          RequestFailure(:final failure) => AssessmentErrorView(
              failure: failure,
              onRetry: () => unawaited(
                context.read<AssessmentResultCubit>().load(widget.attemptId),
              ),
            ),
          RequestSuccess(:final data) => _ResultBody(
              result: data,
              assessmentId: widget.assessmentId,
              attemptId: widget.attemptId,
            ),
        },
      ],
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({
    required this.result,
    required this.assessmentId,
    required this.attemptId,
  });

  final AssessmentResult result;
  final String assessmentId;
  final String attemptId;

  @override
  Widget build(BuildContext context) {
    final passed = result.passed;
    final color = passed ? context.appColors.success : context.colors.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MedicalPanel(
          child: Column(
            children: [
              Icon(
                passed
                    ? Icons.verified_outlined
                    : Icons.replay_circle_filled_outlined,
                size: AppSpacing.xxxl,
                color: color,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                passed ? 'dental.examPassed'.tr() : 'dental.examFailed'.tr(),
                style: context.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700, color: color),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                '${_formatPercentage(result.percentage)}%',
                style: context.textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (result.score != null && result.total != null)
                Text(
                  '${result.score} / ${result.total}',
                  style: context.textTheme.titleMedium,
                ),
              if (result.passScore != null) ...[
                SizedBox(height: AppSpacing.xs),
                Text(
                  '${'dental.examPassScore'.tr()}: '
                  '${_formatPercentage(result.passScore!)}%',
                  style: context.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (result.certificateId != null)
          MedicalPanel(
            child: Row(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  color: context.appColors.success,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: Text('assessment.certificateIssued'.tr())),
              ],
            ),
          ),
        if (result.reviewAvailable == false)
          MedicalPanel(
            child: Text(
              'assessment.reviewLocked'.tr(),
              style: context.textTheme.bodyMedium,
            ),
          )
        else
          AppButton(
            label: 'dental.reviewAnswers'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed(
              'candidateAssessmentReview',
              pathParameters: {
                'assessment': assessmentId,
                'attempt': attemptId,
              },
            ),
          ),
        AppButton(
          label: 'assessment.backToOverview'.tr(),
          onPressed: () => context.pushReplacementNamed(
            'candidateAssessment',
            pathParameters: {'assessment': assessmentId},
          ),
        ),
      ],
    );
  }
}

String _formatPercentage(double value) {
  final fixed = value.toStringAsFixed(2);
  return fixed.endsWith('.00') ? fixed.substring(0, fixed.length - 3) : fixed;
}
