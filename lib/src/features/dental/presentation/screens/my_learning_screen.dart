import 'package:cources/src/imports/imports.dart';

import '../../../../config/delivered_features.dart';
import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/my_learning_cubit.dart';
import 'academy_shared.dart';

/// `GET /v1/candidate/learning` — the whole tree in one call, with the lock
/// state decided by the server.
class AcademyLearningScreen extends StatefulWidget {
  const AcademyLearningScreen({super.key});

  @override
  State<AcademyLearningScreen> createState() => _AcademyLearningScreenState();
}

class _AcademyLearningScreenState extends State<AcademyLearningScreen> {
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
    return MedicalScreen(
      title: 'dental.myLearning'.tr(),
      onRefresh: cubit.load,
      children: [
        const MockModeBanner(),
        academyState<List<LevelDto>>(
          cubit.state,
          onRetry: cubit.load,
          success: (levels) => levels.isEmpty
              ? MedicalEmpty(
                  icon: Icons.school_outlined,
                  title: 'dental.myLearning'.tr(),
                  message: 'mvp.unavailable'.tr(),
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: MedicalPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: MedicalHeading(level.title)),
                if (level.locked) LockChip(reason: level.lockReason),
              ],
            ),
            if (level.description != null) ...[
              SizedBox(height: AppSpacing.xs),
              Text(level.description!, style: context.textTheme.bodySmall),
            ],
            SizedBox(height: AppSpacing.sm),
            AppProgressBar(
              value: level.totalModules == 0
                  ? 0
                  : level.completedModules / level.totalModules,
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              '${level.completedModules}/${level.totalModules} · '
              '${'dental.modules'.tr()}',
              style: context.textTheme.bodySmall,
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
            Text(
              '${module.completedLectures}/${module.totalLectures} · '
              '${'dental.lectures'.tr()}',
              style: context.textTheme.bodySmall,
            ),
            if (!module.locked) ...[
              SizedBox(height: AppSpacing.sm),
              for (final lecture in module.lectures)
                _LectureRow(module: module, lecture: lecture),
              SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  AppTextButton(
                    label: 'dental.discussions'.tr(),
                    onPressed: () => context.pushNamed(
                      'moduleDiscussions',
                      pathParameters: {'module': module.id},
                    ),
                  ),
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
  const _LectureRow({required this.module, required this.lecture});

  final ModuleDto module;
  final LectureSummaryDto lecture;

  @override
  Widget build(BuildContext context) {
    final locked = lecture.locked;
    return AppListTile(
      title: lecture.title,
      subtitle: locked
          ? lockMessage(lecture.lockReason)
          : '${(lecture.durationSeconds / 60).ceil()} ${'mvp.minutes'.tr()}',
      leading: Icon(
        locked
            ? Icons.lock_outline
            : lecture.completed
                ? Icons.check_circle_outline
                : Icons.play_circle_outline,
        color: locked ? context.colors.outline : context.colors.primary,
      ),
      onTap: locked
          ? null
          : () => context.pushNamed('dentalLecture', pathParameters: {
                'module': module.id,
                'lecture': lecture.id,
              }),
    );
  }
}
