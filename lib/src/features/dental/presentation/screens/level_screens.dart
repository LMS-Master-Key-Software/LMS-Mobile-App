import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../domain/dental_catalog.dart';
import '../../domain/course_entitlement.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/candidate_api_cubit.dart';
import '../widgets/dental_access_gate.dart';
import '../../../../services/api/api_dto.dart';
import '../../../../services/api/api_runtime.dart';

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
              title: 'dental.verificationStatus'.tr(),
              subtitle: state.status.name,
              leading: const Icon(Icons.verified_user_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.pushNamed('verificationStatus'))),
      MedicalPanel(
          child: AppListTile(
              title: 'dental.myLevel'.tr(),
              subtitle: level == null
                  ? 'dental.notAssigned'.tr()
                  : '${'dental.level'.tr()} $level',
              leading: const Icon(Icons.layers_outlined),
              onTap: () => context.pushNamed('myLevel'))),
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
                  subtitle:
                      '${module.lectures.where((item) => state.completed.contains(item.id)).length} / ${module.lectures.length} ${'dental.completed'.tr()}',
                  leading: const Icon(Icons.play_circle_outline),
                  onTap: () => context.pushNamed('dentalModule',
                      pathParameters: {'id': module.id}))),
      ] else
        MedicalEmpty(
            icon: Icons.hourglass_empty_outlined,
            title: 'dental.accessPending'.tr(),
            message: 'dental.dashboardPendingHint'.tr(),
            action: AppButton(
                label: 'dental.verificationStatus'.tr(),
                onPressed: () => context.pushNamed('verificationStatus'))),
      AppButton(
          label: 'dental.announcements'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('dentalAnnouncements')),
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

class MyLevelScreen extends StatelessWidget {
  const MyLevelScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateCubit>().state;
    return MedicalScreen(title: 'dental.myLevel'.tr(), children: [
      if (state.status != VerificationStatus.approved || state.level == null)
        MedicalEmpty(
            icon: Icons.hourglass_top_outlined,
            title: 'dental.notAssigned'.tr(),
            message: 'dental.levelPendingHint'.tr())
      else ...[
        MedicalPanel(
            child: Column(children: [
          Icon(Icons.school_outlined,
              size: AppSpacing.xxxl, color: context.colors.primary),
          SizedBox(height: AppSpacing.md),
          MedicalHeading('${'dental.level'.tr()} ${state.level}'),
          Text('dental.assignedLevelHint'.tr()),
        ])),
        AppButton(
            label: 'dental.openLibrary'.tr(),
            onPressed: () => context.pushNamed('levelLibrary',
                pathParameters: {'level': '${state.level}'})),
      ],
      Text('dental.levelAccessNotice'.tr()),
      Text('dental.courseActivationNotice'.tr()),
    ]);
  }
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
  const DentalModuleScreen({super.key, required this.moduleId});
  final String moduleId;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalModule(moduleId: moduleId);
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
          for (final lecture in module.lectures)
            MedicalPanel(
                child: AppListTile(
                    title: lecture.title,
                    subtitle:
                        '${lecture.minutes} ${'mvp.minutes'.tr()} · ${context.watch<CandidateCubit>().state.completed.contains(lecture.id) ? 'dental.completed'.tr() : 'dental.notWatched'.tr()}',
                    leading: const Icon(Icons.play_circle_outline),
                    onTap: () {
                      context
                          .read<CandidateCubit>()
                          .markLectureViewed(lecture.id);
                      context.pushNamed('dentalLecture', pathParameters: {
                        'module': module.id,
                        'lecture': lecture.id
                      });
                    })),
          AppButton(
              label: 'dental.courseConversation'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('dentalConversation',
                  pathParameters: {'id': module.id})),
          AppButton(
              label: 'dental.announcements'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('dentalAnnouncements')),
        ]));
  }
}

class _RemoteDentalModule extends StatefulWidget {
  const _RemoteDentalModule({required this.moduleId});
  final String moduleId;

  @override
  State<_RemoteDentalModule> createState() => _RemoteDentalModuleState();
}

class _RemoteDentalModuleState extends State<_RemoteDentalModule> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (!mounted) return;
    final api = context.read<CandidateApiCubit>();
    api.loadCourse(widget.moduleId);
    api.loadLectures(widget.moduleId);
    api.loadCourseProgress(widget.moduleId);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateApiCubit>().state;
    final courseState = state.courses[widget.moduleId];
    final lectureState = state.lectures[widget.moduleId];
    final progressState = state.courseProgress[widget.moduleId];
    final candidate = context.watch<CandidateCubit>().state;
    if (courseState == null ||
        courseState is RequestInitial ||
        courseState is RequestLoading ||
        lectureState == null ||
        lectureState is RequestInitial ||
        lectureState is RequestLoading) {
      return MedicalScreen(title: 'dental.course'.tr(), children: const [
        Center(child: CircularProgressIndicator()),
      ]);
    }
    if (courseState case RequestFailure(:final failure)) {
      return MedicalScreen(title: 'dental.course'.tr(), children: [
        _ApiFailurePanel(failure: failure, retry: _load),
      ]);
    }
    if (lectureState case RequestFailure(:final failure)) {
      return MedicalScreen(title: 'dental.course'.tr(), children: [
        _ApiFailurePanel(failure: failure, retry: _load),
      ]);
    }
    final course = (courseState as RequestSuccess<ApiCourseDto>).data;
    final lectures =
        (lectureState as RequestSuccess<ApiPage<ApiLectureDto>>).data.items;
    if (course.entitlementStatus != 'active') {
      return MedicalScreen(title: course.title, children: [
        MedicalEmpty(
          icon: Icons.lock_outline,
          title: _remoteEntitlementLabel(course.entitlementStatus).tr(),
          message: course.entitlementStatus == 'expired'
              ? 'dental.courseExpiredHint'.tr()
              : 'dental.courseLockedHint'.tr(),
          action: AppButton(
              label: 'mvp.contact_support'.tr(),
              onPressed: () => context.pushNamed('contactSupport')),
        ),
      ]);
    }
    if (candidate.status != VerificationStatus.approved) {
      return MedicalScreen(title: course.title, children: [
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: 'status.forbidden'.tr(),
            message: 'dental.accessRestricted'.tr()),
      ]);
    }
    final chapterIds = <String>[];
    for (final lecture in lectures) {
      final chapterId = lecture.chapterId ?? '';
      if (!chapterIds.contains(chapterId)) chapterIds.add(chapterId);
    }
    return MedicalScreen(title: course.title, children: [
      if (course.description?.isNotEmpty ?? false) Text(course.description!),
      if (progressState case RequestSuccess(:final data))
        Text('${data.completedLectures} / ${data.totalLectures} '
            '${'dental.completed'.tr()}'),
      if (progressState case RequestFailure(:final failure))
        _ApiFailurePanel(
          failure: failure,
          retry: () => context
              .read<CandidateApiCubit>()
              .loadCourseProgress(widget.moduleId),
        ),
      MedicalHeading('dental.lectures'.tr()),
      if (lectures.isEmpty)
        MedicalEmpty(
            icon: Icons.menu_book_outlined,
            title: 'dental.lectures'.tr(),
            message: 'account.no_notifications'.tr()),
      for (final chapterId in chapterIds) ...[
        if (chapterId.isNotEmpty)
          MedicalHeading(lectures
                  .firstWhere((lecture) => lecture.chapterId == chapterId)
                  .chapterTitle ??
              'dental.lectures'.tr()),
        for (final lecture
            in lectures.where((item) => (item.chapterId ?? '') == chapterId))
          MedicalPanel(
            child: AppListTile(
              title: lecture.title,
              subtitle: lecture.completed
                  ? 'dental.completed'.tr()
                  : '${(lecture.durationSeconds / 60).ceil()} ${'mvp.minutes'.tr()}',
              leading: Icon(lecture.hasVideo == false
                  ? Icons.videocam_off_outlined
                  : Icons.play_circle_outline),
              onTap: () => context.pushNamed('dentalLecture', pathParameters: {
                'module': widget.moduleId,
                'lecture': lecture.id,
              }),
            ),
          ),
      ],
      AppButton(
          label: 'dental.courseConversation'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('dentalConversation',
              pathParameters: {'id': widget.moduleId})),
    ]);
  }
}

String _date(DateTime value) => value.toIso8601String().substring(0, 10);
