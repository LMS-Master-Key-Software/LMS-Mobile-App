import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../config/delivered_features.dart';
import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/level_details_cubit.dart';
import '../bloc/level_progress_cubit.dart';
import 'academy_shared.dart';

/// One level: `GET /v1/levels/{level}`, started via `POST .../start`.
///
/// Opening the screen starts the level. That call is strictly idempotent, so
/// returning here never changes anything the server already pinned.
///
/// What this screen deliberately does **not** show:
///
/// * no "X of Y requirements" counter — the API does not return the
///   requirement list, so any such number would be invented locally;
/// * no restart action for a completed level;
/// * no prompt to re-take the level when a newer release is published: the
///   `release_version` is pinned server-side and stays pinned.
class LevelDetailsScreen extends StatefulWidget {
  const LevelDetailsScreen({super.key, required this.levelId});

  final String levelId;

  @override
  State<LevelDetailsScreen> createState() => _LevelDetailsScreenState();
}

class _LevelDetailsScreenState extends State<LevelDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_load());
    });
  }

  Future<void> _load() async {
    await context.read<LevelDetailsCubit>().load(widget.levelId);
    if (!mounted) return;
    // The candidate opened the level: pin the release. Idempotent, so it is
    // safe on every visit. Going straight to an assessment instead would pin
    // the same release when the attempt starts.
    await context.read<LevelProgressCubit>().start(widget.levelId);
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<LevelDetailsCubit>();
    final progress = context.watch<LevelProgressCubit>();

    // A named access failure takes over the whole screen; it is not something
    // the candidate can retry away on this page.
    final blocking = switch (details.state) {
      RequestFailure(:final failure) when isFullScreenFailure(failure) =>
        failure,
      _ => switch (progress.state) {
          RequestFailure(:final failure) when isFullScreenFailure(failure) =>
            failure,
          _ => null,
        },
    };
    if (blocking != null) {
      return MedicalScreen(
        title: 'dental.myLevel'.tr(),
        children: [
          ApiFailureView(
            failure: blocking,
            action: AppButton(
              label: 'mvp.contact_support'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.push(AppRoutes.contactSupport),
            ),
          ),
        ],
      );
    }

    return MedicalScreen(
      title: 'dental.myLevel'.tr(),
      onRefresh: _load,
      children: [
        const MockModeBanner(),
        academyState<LevelDto>(
          details.state,
          onRetry: () => unawaited(_load()),
          success: (level) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MedicalHeading(level.title),
              if (level.description != null) ...[
                SizedBox(height: AppSpacing.xs),
                Text(level.description!, style: context.textTheme.bodySmall),
              ],
              SizedBox(height: AppSpacing.md),
              LevelProgressPanel(state: progress.state),
              SizedBox(height: AppSpacing.md),
              if (level.locked)
                MedicalPanel(child: LockChip(reason: level.lockReason))
              else ...[
                MedicalHeading('dental.modules'.tr()),
                for (final module in level.modules)
                  _ModuleRow(module: module, levelId: level.id),
                if (level.hasFinalExam &&
                    (level.finalExamAssessmentId != null ||
                        DeliveredFeatures.undeliveredVisible))
                  AppButton(
                    key: const Key('level-final-exam'),
                    label: 'dental.levelFinalExam'.tr(),
                    variant: ButtonVariant.outline,
                    isFullWidth: true,
                    onPressed: () => level.finalExamAssessmentId == null
                        ? context.pushNamed(
                            'levelExam',
                            pathParameters: {'level': level.id},
                          )
                        : context.pushNamed(
                            'candidateAssessment',
                            pathParameters: {
                              'assessment': level.finalExamAssessmentId!,
                            },
                            queryParameters: {'level': level.id},
                          ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Server-owned level state. Every value here comes from
/// `GET /v1/levels/{level}/progress`; nothing is computed.
class LevelProgressPanel extends StatelessWidget {
  const LevelProgressPanel({super.key, required this.state});

  final RequestState<LevelProgressDto?> state;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case RequestInitial() || RequestLoading():
        return const MedicalListSkeleton(items: 1);

      case RequestFailure(:final failure):
        // A failed pin must not look like "not started".
        return MedicalPanel(
          child: Row(
            children: [
              Icon(Icons.sync_problem_outlined, color: context.colors.error),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(apiFailureCopy(failure).message)),
            ],
          ),
        );

      case RequestSuccess(:final data):
        // `null` is a valid answer: the level simply has no pin yet.
        if (data == null) {
          return MedicalPanel(
            key: const Key('level-progress-not-started'),
            child: Row(
              children: [
                Icon(Icons.play_circle_outline, color: context.colors.primary),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: Text('level.notStarted'.tr())),
              ],
            ),
          );
        }

        final completed = data.isCompleted;
        final color =
            completed ? context.appColors.success : context.colors.primary;
        return MedicalPanel(
          key: Key(completed
              ? 'level-progress-completed'
              : 'level-progress-in-progress'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    completed
                        ? Icons.verified_outlined
                        : Icons.timelapse_outlined,
                    color: color,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      completed
                          ? 'level.statusCompleted'.tr()
                          : 'level.statusInProgress'.tr(),
                      style: context.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700, color: color),
                    ),
                  ),
                ],
              ),
              // The status above is the point of this panel; the start date
              // is a detail the server may not report.
              if (data.startedAt case final started?) ...[
                SizedBox(height: AppSpacing.xs),
                Text(
                  'level.startedOn'.tr(args: [_format(context, started)]),
                  style: context.textTheme.bodySmall
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
              if (completed && data.completedAt != null)
                Text(
                  'level.completedOnValue'
                      .tr(args: [_format(context, data.completedAt!)]),
                  key: const Key('level-progress-completed-at'),
                  style: context.textTheme.bodySmall
                      ?.copyWith(color: context.appColors.success),
                ),
            ],
          ),
        );
    }
  }

  String _format(BuildContext context, DateTime value) =>
      DateFormat.yMMMMd(context.locale.toString()).format(value.toLocal());
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({required this.module, required this.levelId});

  final ModuleDto module;

  /// Handed to the module screen so its exams can reach the completion
  /// re-check; the module payload does not name its level.
  final String levelId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppListTile(
        title: module.title,
        subtitle: module.description,
        leading: Icon(
          module.locked ? Icons.lock_outline : Icons.menu_book_outlined,
          color: context.colors.primary,
        ),
        onTap: module.locked
            ? null
            : () => context.pushNamed(
                  'dentalModule',
                  pathParameters: {'id': module.id},
                  queryParameters: {'level': levelId},
                ),
      ),
    );
  }
}
