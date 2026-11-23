import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../domain/dental_catalog.dart';
import '../../domain/course_entitlement.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/candidate_api_cubit.dart';
import '../bloc/module_details_cubit.dart';
import '../widgets/dental_access_gate.dart';
import '../../../../services/api/academy_dto.dart';
import '../../../../services/api/api_dto.dart';
import '../../../../services/api/api_runtime.dart';
import 'academy_shared.dart';

class DentalDashboardScreen extends StatelessWidget {
  const DentalDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateCubit>().state;
    final level = state.level;
    final activeModules = DentalCatalog.modules
        .where((module) => state.canAccessCourse(module))
        .toList();
    final recent =
        state.recentLectures.where((id) => _canViewLecture(state, id)).toList();
    return MedicalScreen(title: 'dental.dashboard'.tr(), children: [
      if (!state.localContentEnabled)
        MedicalPanel(child: Text('dental.courseApiUnavailable'.tr())),
      MedicalPanel(
          child: AppListTile(
              title: 'dental.myLevel'.tr(),
              subtitle: level == null
                  ? 'dental.notAssigned'.tr()
                  : '${'dental.level'.tr()} $level',
              leading: const Icon(Icons.layers_outlined),
              onTap: () => openLevelLibrary(context))),
      if (state.status == VerificationStatus.approved && level != null) ...[
        MedicalHeading('dental.recentLectures'.tr()),
        if (recent.isEmpty)
          MedicalPanel(child: Text('dental.noRecentLectures'.tr()))
        else
          for (final id in recent.take(2)) _RecentLectureTile(lectureId: id),
        AppButton(
            label: 'dental.viewLearningHistory'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed('dentalLearningHistory')),
        MedicalHeading('dental.continueLearning'.tr()),
        if (activeModules.isEmpty)
          MedicalPanel(child: Text('dental.noActiveCourses'.tr())),
        for (final module in activeModules)
          MedicalPanel(
              child: AppListTile(
                  title: module.title,
                  subtitle: module.description,
                  leading: const Icon(Icons.play_circle_outline),
                  onTap: () => context.pushNamed('dentalModule',
                      pathParameters: {'id': module.id}))),
      ] else
        MedicalEmpty(
            icon: Icons.hourglass_empty_outlined,
            title: 'dental.accessPending'.tr(),
            message: 'dental.dashboardPendingHint'.tr(),
            action: AppButton(
                label: 'mvp.help_support'.tr(),
                onPressed: () => context.pushNamed('helpSupport'))),
      AppButton(
          label: 'dental.notifications'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('notifications')),
      AppButton(
          label: 'dental.deviceInfo'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('deviceInfo')),
    ]);
  }
}

class DentalLearningHistoryScreen extends StatelessWidget {
  const DentalLearningHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateCubit>().state;
    final level = state.level;
    final recent =
        state.recentLectures.where((id) => _canViewLecture(state, id)).toList();
    if (level == null) {
      return MedicalScreen(title: 'dental.learningHistory'.tr(), children: [
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'dental.notAssigned'.tr(),
            message: 'dental.levelPendingHint'.tr())
      ]);
    }
    return DentalAccessGate(
        level: level,
        child: MedicalScreen(title: 'dental.learningHistory'.tr(), children: [
          MedicalHeading('dental.recentLectures'.tr()),
          if (recent.isEmpty)
            MedicalEmpty(
                icon: Icons.history_outlined,
                title: 'dental.noRecentLectures'.tr(),
                message: 'dental.openLibraryHint'.tr(),
                action: AppButton(
                    label: 'dental.openLibrary'.tr(),
                    onPressed: () => context.pushNamed('levelLibrary',
                        pathParameters: {'level': '$level'})))
          else
            for (final id in recent) _RecentLectureTile(lectureId: id),
          MedicalHeading('dental.completedLectures'.tr()),
          if (recent.where(state.completed.contains).isEmpty)
            MedicalPanel(child: Text('dental.noCompletedLectures'.tr()))
          else
            for (final id in recent.where(state.completed.contains))
              _RecentLectureTile(lectureId: id),
        ]));
  }
}

class _RecentLectureTile extends StatelessWidget {
  const _RecentLectureTile({required this.lectureId});
  final String lectureId;
  @override
  Widget build(BuildContext context) {
    for (final module in DentalCatalog.modules) {
      for (final lecture in module.lectures) {
        if (lecture.id != lectureId ||
            !context.watch<CandidateCubit>().state.canAccessCourse(module)) {
          continue;
        }
        final state = context.watch<CandidateCubit>().state;
        final seconds = state.positions[lectureId] ?? 0;
        return MedicalPanel(
            child: AppListTile(
                title: lecture.title,
                subtitle: state.completed.contains(lectureId)
                    ? 'dental.completed'.tr()
                    : '${'dental.resumeAt'.tr()} ${Duration(seconds: seconds).inMinutes} ${'mvp.minutes'.tr()}',
                leading: const Icon(Icons.play_circle_outline),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('dentalLecture',
                        pathParameters: {
                          'module': module.id,
                          'lecture': lectureId
                        })));
      }
    }
    return const SizedBox.shrink();
  }
}

/// Opens the level library for the candidate's assigned level.
///
/// Replaces the former "My assigned level" screen, which only forwarded here.
/// When no level is assigned yet, [DentalAccessGate] inside the library shows
/// the pending-assignment state.
void openLevelLibrary(BuildContext context) {
  final level = context.read<CandidateCubit>().state.level ?? 0;
  context.pushNamed('levelLibrary', pathParameters: {'level': '$level'});
}

class LevelLibraryScreen extends StatelessWidget {
  const LevelLibraryScreen({super.key, required this.level});
  final int level;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteLevelLibrary(level: level);
    }
    return DentalAccessGate(
        level: level,
        child: MedicalScreen(title: '${'dental.level'.tr()} $level', children: [
          Text('dental.libraryIntro'.tr()),
          Text('dental.courseActivationNotice'.tr()),
          for (final module
              in DentalCatalog.modules.where((item) => item.level == level))
            MedicalPanel(
                child: AppListTile(
                    title: module.title,
                    subtitle:
                        '${module.description} · ${_courseStatusLabel(context.watch<CandidateCubit>().state, module).tr()}',
                    leading: Icon(context
                            .watch<CandidateCubit>()
                            .state
                            .canAccessCourse(module)
                        ? Icons.menu_book_outlined
                        : Icons.lock_outline),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed('dentalModule',
                        pathParameters: {'id': module.id}))),
        ]));
  }
}

class _RemoteLevelLibrary extends StatefulWidget {
  const _RemoteLevelLibrary({required this.level});
  final int level;

  @override
  State<_RemoteLevelLibrary> createState() => _RemoteLevelLibraryState();
}

class _RemoteLevelLibraryState extends State<_RemoteLevelLibrary> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CandidateApiCubit>().loadCatalog(level: widget.level);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.catalog;
    return MedicalScreen(
      title: '${'dental.level'.tr()} ${widget.level}',
      children: [
        Text('dental.libraryIntro'.tr()),
        Text('dental.courseActivationNotice'.tr()),
        switch (request) {
          RequestInitial() ||
          RequestLoading() =>
            const Center(child: CircularProgressIndicator()),
          RequestFailure(:final failure) => _ApiFailurePanel(
              failure: failure,
              retry: () => context
                  .read<CandidateApiCubit>()
                  .loadCatalog(level: widget.level),
            ),
          RequestSuccess(:final data) => _RemoteCourseList(
              courses: data.items
                  .where((course) => course.level == widget.level)
                  .toList(),
              emptyMessage: 'dental.noActiveCourses'.tr(),
            ),
        },
      ],
    );
  }
}

class _RemoteCourseList extends StatelessWidget {
  const _RemoteCourseList({required this.courses, required this.emptyMessage});
  final List<ApiCourseDto> courses;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return MedicalEmpty(
          icon: Icons.menu_book_outlined,
          title: 'dental.noActiveCourses'.tr(),
          message: emptyMessage);
    }
    return Column(children: [
      for (final course in courses)
        MedicalPanel(
          child: AppListTile(
            title: course.title,
            subtitle: _remoteEntitlementLabel(course.entitlementStatus).tr(),
            leading: Icon(course.entitlementStatus == 'active'
                ? Icons.menu_book_outlined
                : Icons.lock_outline),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context
                .pushNamed('dentalModule', pathParameters: {'id': course.id}),
          ),
        ),
    ]);
  }
}

String _remoteEntitlementLabel(String status) => switch (status) {
      'active' => 'dental.courseActive',
      'expired' => 'dental.courseExpired',
      'revoked' => 'dental.courseRevoked',
      'suspended' => 'dental.courseSuspended',
      _ => 'dental.courseLocked',
    };

class _ApiFailurePanel extends StatelessWidget {
  const _ApiFailurePanel({required this.failure, required this.retry});
  final Failure failure;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final forbidden = failure is ForbiddenFailure;
    return MedicalEmpty(
      icon: forbidden ? Icons.lock_outline : Icons.cloud_off_outlined,
      title: forbidden ? 'status.forbidden'.tr() : 'status.server'.tr(),
      message: failure.message,
      action: AppButton(label: 'status.retry'.tr(), onPressed: retry),
    );
  }
}

bool _canViewLecture(CandidateState state, String lectureId) {
  for (final module in DentalCatalog.modules) {
    if (module.lectures.any((lecture) => lecture.id == lectureId)) {
      return state.canAccessCourse(module);
    }
  }
  return false;
}

String _courseStatusLabel(CandidateState state, DentalModule module) {
  if (state.canAccessCourse(module)) return 'dental.courseActive';
  return switch (state.entitlementStatus(module.id)) {
    CourseEntitlementStatus.expired => 'dental.courseExpired',
    CourseEntitlementStatus.revoked => 'dental.courseRevoked',
    CourseEntitlementStatus.suspended => 'dental.courseSuspended',
    _ => 'dental.courseLocked',
  };
}

class DentalModuleScreen extends StatelessWidget {
  const DentalModuleScreen({super.key, required this.moduleId, this.levelId});
  final String moduleId;

  /// Carried from the level tree so a module exam can reach the completion
  /// re-check. The module payload does not name its level.
  final String? levelId;

  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalModule(moduleId: moduleId, levelId: levelId);
    }
    final module = DentalCatalog.module(moduleId);
    if (module == null) {
      return MedicalScreen(
          title: 'dental.course'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final entitlement =
        context.watch<CandidateCubit>().state.entitlements[module.id];
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: module.title, children: [
          MedicalPanel(child: Text(module.description)),
          if (entitlement != null)
            MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      '${'dental.activatedOn'.tr()}: ${_date(entitlement.activatedAt)}'),
                  if (entitlement.expiresAt != null)
                    Text(
                        '${'dental.expiresOn'.tr()}: ${_date(entitlement.expiresAt!)}'),
                ])),
          MedicalHeading('dental.lectures'.tr()),
          for (final lecture in module.lectures) ...[
            MedicalPanel(
                child: AppListTile(
                    title: lecture.title,
                    subtitle:
                        '${lecture.minutes} ${'mvp.minutes'.tr()} · ${context.watch<CandidateCubit>().state.completed.contains(lecture.id) ? 'dental.completed'.tr() : 'dental.notWatched'.tr()}',
                    leading: const Icon(Icons.play_circle_outline),
                    onTap: () {
                      context.pushNamed('dentalLecture', pathParameters: {
                        'module': module.id,
                        'lecture': lecture.id
                      });
                    })),
          ],
        ]));
  }
}

class _RemoteDentalModule extends StatefulWidget {
  const _RemoteDentalModule({required this.moduleId, this.levelId});
  final String moduleId;
  final String? levelId;

  @override
  State<_RemoteDentalModule> createState() => _RemoteDentalModuleState();
}

/// `GET /v1/modules/{module}` — the delivered module endpoint.
///
/// One call returns the module and its lectures, with `locked`, `completed`
/// and the exam link all decided by the server. The old three-call course
/// flow (`/v1/courses/{id}`, `.../lectures`, `.../progress`) is gone, and so
/// is the entitlement gate that went with it: entitlements are not a concept
/// the delivered API has.
class _RemoteDentalModuleState extends State<_RemoteDentalModule> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (!mounted) return;
    unawaited(context.read<ModuleDetailsCubit>().load(widget.moduleId));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ModuleDetailsCubit>().state;

    // A named access failure owns the whole screen; it is not retryable here.
    if (state case RequestFailure(:final failure)
        when isFullScreenFailure(failure)) {
      return MedicalScreen(title: 'dental.course'.tr(), children: [
        ApiFailureView(
          failure: failure,
          action: AppButton(
            label: 'mvp.contact_support'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.push(AppRoutes.contactSupport),
          ),
        ),
      ]);
    }

    return MedicalScreen(
      title: switch (state) {
        RequestSuccess(:final data) => data.title,
        _ => 'dental.course'.tr(),
      },
      onRefresh: () async => _load(),
      children: [
        academyState<ModuleDto>(
          state,
          onRetry: _load,
          success: (module) =>
              _ModuleBody(module: module, levelId: widget.levelId),
        ),
      ],
    );
  }
}

class _ModuleBody extends StatelessWidget {
  const _ModuleBody({required this.module, this.levelId});

  final ModuleDto module;
  final String? levelId;

  Map<String, String> get _levelQuery =>
      levelId == null || levelId!.isEmpty ? const {} : {'level': levelId!};

  @override
  Widget build(BuildContext context) {
    if (module.locked) {
      return MedicalPanel(child: LockChip(reason: module.lockReason));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (module.description?.isNotEmpty ?? false)
          MedicalPanel(child: Text(module.description!)),
        // Server-owned counters. Absent from the payload they are 0/0, so the
        // line only shows when the server actually sent them.
        if (module.totalLectures > 0)
          Text(
            '${module.completedLectures} / ${module.totalLectures} '
            '${'dental.completed'.tr()}',
            style: context.textTheme.bodySmall,
          ),
        MedicalHeading('dental.lectures'.tr()),
        if (module.lectures.isEmpty)
          MedicalEmpty(
            icon: Icons.menu_book_outlined,
            title: 'dental.lectures'.tr(),
            message: 'account.no_notifications'.tr(),
          ),
        for (final lecture in module.lectures) ...[
          MedicalPanel(
            child: AppListTile(
              title: lecture.title,
              subtitle: lecture.completed
                  ? 'dental.completed'.tr()
                  : '${(lecture.durationSeconds / 60).ceil()} '
                      '${'mvp.minutes'.tr()}',
              leading: Icon(
                lecture.locked
                    ? Icons.lock_outline
                    : lecture.hasVideo == false
                        ? Icons.videocam_off_outlined
                        : Icons.play_circle_outline,
                color: context.colors.primary,
              ),
              onTap: lecture.locked
                  ? null
                  : () => context.pushNamed(
                        'dentalLecture',
                        pathParameters: {
                          'module': module.id,
                          'lecture': lecture.id,
                        },
                        queryParameters: _levelQuery,
                      ),
            ),
          ),
          // The lecture quiz is an assessment like any other: it opens the
          // delivered attempt flow, never the retired local quiz.
          if (lecture.hasQuiz && lecture.quizAssessmentId != null)
            MedicalPanel(
              child: AppListTile(
                title:
                    'dental.quizForLecture'.tr(args: <String>[lecture.title]),
                leading: const Icon(Icons.quiz_outlined),
                onTap: () => context.pushNamed(
                  'candidateAssessment',
                  pathParameters: {'assessment': lecture.quizAssessmentId!},
                  queryParameters: _levelQuery,
                ),
              ),
            ),
        ],
        if (module.hasExam && module.examAssessmentId != null)
          AppButton(
            key: const Key('module-exam'),
            label: 'dental.moduleExam'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.pushNamed(
              'candidateAssessment',
              pathParameters: {'assessment': module.examAssessmentId!},
              queryParameters: _levelQuery,
            ),
          ),
      ],
    );
  }
}

String _date(DateTime value) => value.toIso8601String().substring(0, 10);
