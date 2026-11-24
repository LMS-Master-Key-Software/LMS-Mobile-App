import 'package:cources/src/imports/imports.dart';

import '../../../../config/delivered_features.dart';
import '../../../../services/api/academy_dto.dart';
import '../../../auth/presentation/providers/session_bloc.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/my_learning_cubit.dart';
import 'academy_shared.dart';

/// `GET /v1/my-levels` — the whole tree in one call, with the lock state
/// decided by the server.
///
/// This is the **only** learning surface in the app. The older
/// `/v1/candidate/courses` tiles and the local `DentalCatalog` are no longer
/// read by any navigation tab.
class AcademyLearningScreen extends StatelessWidget {
  const AcademyLearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MyLearningCubit>();
    return MedicalScreen(
      title: programTitleOf(cubit.state) ?? 'dental.myLearning'.tr(),
      onRefresh: cubit.load,
      children: const [AcademyLearningView()],
    );
  }
}

/// The program name for the screen header, from the first level returned by
/// `GET /v1/my-levels` (`data[0].program.title`).
///
/// `null` whenever the server has not supplied a usable one — still loading,
/// an empty list, no embedded program, or a blank title — and the caller then
/// falls back to the static heading.
String? programTitleOf(RequestState<List<LevelDto>> state) {
  if (state is! RequestSuccess<List<LevelDto>>) return null;
  final title = state.data.firstOrNull?.program?.title.trim();
  return title == null || title.isEmpty ? null : title;
}

/// The level list without a Scaffold, so it can be embedded in the home tab
/// as well as pushed as its own route.
///
/// Loads `GET /v1/my-levels` on mount. Tapping a level opens
/// [LevelDetailsScreen], which issues the idempotent
/// `POST /v1/levels/{level}/start`.
class AcademyLearningView extends StatefulWidget {
  const AcademyLearningView({super.key, this.showHeading = false});

  /// Renders a heading above the list. The route screen already has an app
  /// bar title, so only the embedded tab asks for one.
  final bool showHeading;

  @override
  State<AcademyLearningView> createState() => _AcademyLearningViewState();
}

class _AcademyLearningViewState extends State<AcademyLearningView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MyLearningCubit>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MyLearningCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeading) ...[
          MedicalHeading(
            programTitleOf(cubit.state) ?? 'dental.myLearning'.tr(),
          ),
          SizedBox(height: AppSpacing.sm),
        ],
        const MockModeBanner(),
        academyState<List<LevelDto>>(
          cubit.state,
          onRetry: cubit.load,
          success: (levels) => levels.isEmpty
              ? MedicalEmpty(
                  icon: Icons.school_outlined,
                  title: 'dental.myLearning'.tr(),
                  message: 'dental.notAssigned'.tr(),
                  action: AppButton(
                      label: 'status.retry'.tr(), onPressed: cubit.load),
                )
              : Column(
                  children: [
                    for (final level in levels) _LevelCard(level: level),
                  ],
                ),
        ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level});

  final LevelDto level;

  void _open(BuildContext context) => context.pushNamed(
        'levelDetails',
        pathParameters: {'level': level.id},
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: MedicalPanel(
        // The whole card opens the level, so the header above "Open level" is
        // tappable too. The button below stays for discoverability.
        onTap: () => _open(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: MedicalHeading(level.title)),
                // The lock reason is free text from the server, so it must be
                // allowed to shrink rather than overflow the row.
                if (level.locked)
                  Flexible(child: LockChip(reason: level.lockReason)),
              ],
            ),
            if (level.description != null) ...[
              SizedBox(height: AppSpacing.xs),
              Text(level.description!, style: context.textTheme.bodySmall),
            ],
            SizedBox(height: AppSpacing.sm),
            // No local "X of Y" level counter: the API does not return the
            // completion requirement list, so any number here would be
            // invented. Level status comes from
            // `GET /v1/levels/{level}/progress` on the level screen.
            AppButton(
              key: Key('open-level-${level.id}'),
              label: 'level.open'.tr(),
              variant: ButtonVariant.outline,
              isFullWidth: true,
              onPressed: () => _open(context),
            ),
            if (!level.locked) ...[
              SizedBox(height: AppSpacing.sm),
              for (final module in level.modules)
                _ModuleTile(level: level, module: module),
              if (level.hasFinalExam &&
                  (level.finalExamAssessmentId != null ||
                      DeliveredFeatures.undeliveredVisible))
                AppButton(
                  label: 'dental.levelFinalExam'.tr(),
                  variant: ButtonVariant.outline,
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
                          // The level is known here; the assessment payload
                          // does not carry it yet.
                          queryParameters: {'level': level.id},
                        ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.level, required this.module});

  final LevelDto level;
  final ModuleDto module;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child:
                      Text(module.title, style: context.textTheme.titleSmall),
                ),
                if (module.locked) LockChip(reason: module.lockReason),
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            // `lectures_count` is the only lecture number the level tree
            // returns. The old `completed/total` pair read two fields the API
            // never sends, so it always rendered "0/0".
            Text(
              '${module.lecturesCount} · ${'dental.lectures'.tr()}',
              style: context.textTheme.bodySmall,
            ),
            if (!module.locked) ...[
              SizedBox(height: AppSpacing.sm),
              for (final lecture in module.lectures)
                _LectureRow(level: level, module: module, lecture: lecture),
              SizedBox(height: AppSpacing.xs),
              // Discussions is reached from the bottom navigation tab, not
              // from inside a module card.
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  if (module.hasExam &&
                      (module.examAssessmentId != null ||
                          DeliveredFeatures.undeliveredVisible))
                    AppTextButton(
                      label: 'dental.moduleExam'.tr(),
                      onPressed: () => module.examAssessmentId == null
                          ? context.pushNamed(
                              'moduleExam',
                              pathParameters: {'module': module.id},
                            )
                          : context.pushNamed(
                              'candidateAssessment',
                              pathParameters: {
                                'assessment': module.examAssessmentId!,
                              },
                              queryParameters: {'level': level.id},
                            ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LectureRow extends StatelessWidget {
  const _LectureRow({
    required this.level,
    required this.module,
    required this.lecture,
  });

  final LevelDto level;
  final ModuleDto module;
  final LectureSummaryDto lecture;

  @override
  Widget build(BuildContext context) {
    final locked = lecture.locked;
    // Video needs a real session. A guest sees the lecture in the tree but is
    // sent to the sign-in prompt instead of the player, which the route gate
    // would refuse anyway.
    final guest = context.watch<SessionBloc>().state.isGuest;
    return AppListTile(
      title: lecture.title,
      subtitle: locked
          ? lockMessage(lecture.lockReason)
          : guest
              ? 'mvp.account_required'.tr()
              : '${(lecture.durationSeconds / 60).ceil()} ${'mvp.minutes'.tr()}',
      leading: Icon(
        locked || guest
            ? Icons.lock_outline
            : lecture.completed
                ? Icons.check_circle_outline
                : Icons.play_circle_outline,
        color:
            locked || guest ? context.colors.outline : context.colors.primary,
      ),
      onTap: locked
          ? null
          : guest
              ? () => context.push(AppRoutes.authRequired)
              : () => context.pushNamed(
                    'dentalLecture',
                    pathParameters: {
                      'module': module.id,
                      'lecture': lecture.id,
                    },
                    queryParameters: {'level': level.id},
                  ),
    );
  }
}
