import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/dental/domain/dental_catalog.dart';
import 'package:cources/src/features/dental/domain/course_entitlement.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_api_cubit.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';

class DentalHomeTab extends StatelessWidget {
  const DentalHomeTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<CandidateCubit>().state;
    final ready = s.level != null && s.canBrowseLevel(s.level!);
    final activeModules = DentalCatalog.modules
        .where((module) => s.canAccessCourse(module))
        .toList();
    final recent = s.recentLectures
        .where((id) => activeModules.any(
            (module) => module.lectures.any((lecture) => lecture.id == id)))
        .toList();
    return _Tab('dental.dashboard', [
      if (s.backendRequest is RequestLoading)
        const MedicalPanel(child: Center(child: CircularProgressIndicator())),
      if (s.backendRequest case RequestFailure(:final failure))
        MedicalEmpty(
          icon: Icons.cloud_off_outlined,
          title: 'status.server'.tr(),
          message: failure.message,
          action: AppButton(
            label: 'status.retry'.tr(),
            onPressed: () =>
                context.read<CandidateCubit>().refreshFromBackend(),
          ),
        ),
      Text(s.name.isEmpty ? 'dental.platform'.tr() : s.name,
          style: context.textTheme.titleLarge),
      if (!s.localContentEnabled)
        MedicalPanel(child: Text('dental.courseApiUnavailable'.tr())),
      _Link('dental.verificationStatus', 'verificationStatus',
          Icons.verified_user_outlined,
          subtitle: _status(s.status).tr()),
      _Link('dental.myLevel', 'myLevel', Icons.layers_outlined,
          subtitle: s.level == null
              ? 'dental.notAssigned'.tr()
              : '${'dental.level'.tr()} ${s.level}'),
      if (ready) ...[
        _Progress(s.level!),
        MedicalHeading('dental.continueLearning'.tr()),
        if (recent.isEmpty)
          Text(activeModules.isEmpty
              ? 'dental.noActiveCourses'.tr()
              : 'dental.noRecentLectures'.tr())
        else
          _Lecture(recent.first),
        AppButton(
            label: 'dental.openLibrary'.tr(),
            onPressed: () =>
                context.read<CourseBloc>().add(const CourseTabChanged(1))),
        if (activeModules.isNotEmpty) ...[
          MedicalHeading('dental.availableQuizzes'.tr()),
          for (final m in activeModules.take(1))
            for (final l in m.lectures.take(1))
              _Link(l.title, 'dentalQuiz', Icons.quiz_outlined,
                  localizedTitle: false,
                  subtitle: 'dental.lectureQuiz'.tr(),
                  params: {'module': m.id, 'lecture': l.id}),
        ],
      ] else
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: _accessTitle(s).tr(),
            message: _accessMessage(s).tr(),
            action: AppButton(
                label: s.status == VerificationStatus.unregistered
                    ? 'dental.beginDemo'.tr()
                    : 'dental.verificationStatus'.tr(),
                onPressed: () => context.pushNamed(
                    s.status == VerificationStatus.unregistered
                        ? 'candidateWelcome'
                        : 'verificationStatus'))),
      const _Link('dental.announcements', 'dentalAnnouncements',
          Icons.campaign_outlined),
      const _Link(
          'dental.notifications', 'notifications', Icons.notifications_none),
    ]);
  }
}

class DentalLevelTab extends StatelessWidget {
  const DentalLevelTab({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      final level = context.watch<CandidateCubit>().state.level;
      if (level == null) {
        return _Tab('dental.myLevel', [
          MedicalEmpty(
              icon: Icons.lock_outline,
              title: 'dental.notAssigned'.tr(),
              message: 'dental.levelPendingHint'.tr()),
        ]);
      }
      return _RemoteHomeCourses(level: level);
    }
    final s = context.watch<CandidateCubit>().state;
    final level = s.level;
    return _Tab('dental.myLevel', [
      if (!s.localContentEnabled)
        MedicalEmpty(
            icon: Icons.cloud_off_outlined,
            title: 'status.maintenance'.tr(),
            message: 'dental.courseApiUnavailable'.tr())
      else if (level == null || !s.canBrowseLevel(level))
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: _accessTitle(s).tr(),
            message: _accessMessage(s).tr(),
            action: AppButton(
                label: 'dental.verificationStatus'.tr(),
                onPressed: () => context.pushNamed('verificationStatus')))
      else ...[
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading('${'dental.level'.tr()} $level'),
          Text('dental.assignedLevelHint'.tr())
        ])),
        _Progress(level),
        for (final m in DentalCatalog.modules.where((m) => m.level == level))
          _Link(m.title, 'dentalModule', Icons.menu_book_outlined,
              localizedTitle: false,
              subtitle: '${m.description} · ${_courseStatus(s, m).tr()}',
              params: {'id': m.id}),
      ],
    ]);
  }
}

class DentalLearningTab extends StatelessWidget {
  const DentalLearningTab({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return const _RemoteHomeCourses();
    }
    final s = context.watch<CandidateCubit>().state;
    final level = s.level;
    return _Tab('mvp.my_learning', [
      if (level == null || !s.canBrowseLevel(level))
        MedicalEmpty(
            icon: Icons.lock_outline,
            title: _accessTitle(s).tr(),
            message: _accessMessage(s).tr(),
            action: AppButton(
                label: 'dental.verificationStatus'.tr(),
                onPressed: () => context.pushNamed('verificationStatus')))
      else ...[
        _Progress(level),
        if (!DentalCatalog.modules.any(s.canAccessCourse))
          MedicalPanel(child: Text('dental.noActiveCourses'.tr())),
        MedicalHeading('dental.recentLectures'.tr()),
        if (s.recentLectures.where((id) => _canViewLecture(s, id)).isEmpty)
          Text('dental.noRecentLectures'.tr())
        else
          for (final id
              in s.recentLectures.where((id) => _canViewLecture(s, id)).take(3))
            _Lecture(id),
        const _Link('dental.learningHistory', 'dentalLearningHistory',
            Icons.history_outlined),
        MedicalHeading('dental.completedLectures'.tr()),
        Text(
            '${s.completed.where((id) => _canViewLecture(s, id)).length} ${'dental.completed'.tr()}'),
        MedicalHeading('dental.quizAttempts'.tr()),
        if (s.quizAttempts.isEmpty)
          Text('dental.noQuizAttempts'.tr())
        else
          for (final m in DentalCatalog.modules.where(s.canAccessCourse))
            for (final l in m.lectures)
              if (s.quizAttempts.containsKey(l.id))
                _Link(l.title, 'dentalQuizResult', Icons.quiz_outlined,
                    localizedTitle: false,
                    subtitle: 'dental.quizAttempts'.tr(),
                    params: {'module': m.id, 'lecture': l.id}),
      ],
    ]);
  }
}

class DentalDiscussionsTab extends StatelessWidget {
  const DentalDiscussionsTab({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      final request = context.watch<CandidateApiCubit>().state.myCourses;
      if (request is RequestInitial) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            context.read<CandidateApiCubit>().loadMyCourses();
          }
        });
      }
      return _Tab('dental.discussions', [
        Text('dental.localDiscussionNotice'.tr()),
        switch (request) {
          RequestInitial() ||
          RequestLoading() =>
            const Center(child: CircularProgressIndicator()),
          RequestFailure(:final failure) => _RemoteTabError(
              failure: failure,
              retry: () => context.read<CandidateApiCubit>().loadMyCourses(),
            ),
          RequestSuccess(:final data) => _DiscussionCourseLinks(
              courses: data.items
                  .where((item) => item.entitlementStatus == 'active')
                  .toList()),
        },
      ]);
    }
    final s = context.watch<CandidateCubit>().state;
    final level = s.level;
    return _Tab('dental.discussions', [
      if (level == null || !s.canBrowseLevel(level))
        MedicalEmpty(
            icon: Icons.forum_outlined,
            title: _accessTitle(s).tr(),
            message: _accessMessage(s).tr())
      else ...[
        if (!DentalCatalog.modules.any(s.canAccessCourse))
          MedicalPanel(child: Text('dental.noActiveCourses'.tr())),
        MedicalHeading('dental.lectureAsk'.tr()),
        for (final m in DentalCatalog.modules.where(s.canAccessCourse))
          for (final l in m.lectures)
            _Link(l.title, 'dentalAsk', Icons.question_answer_outlined,
                localizedTitle: false,
                subtitle: 'dental.lectureAsk'.tr(),
                params: {'module': m.id, 'lecture': l.id}),
        MedicalHeading('dental.courseConversation'.tr()),
        for (final m in DentalCatalog.modules.where(s.canAccessCourse))
          _Link(m.title, 'dentalConversation', Icons.forum_outlined,
              localizedTitle: false,
              subtitle: 'dental.courseConversation'.tr(),
              params: {'id': m.id}),
      ],
    ]);
  }
}

class _RemoteHomeCourses extends StatefulWidget {
  const _RemoteHomeCourses({this.level});
  final int? level;

  @override
  State<_RemoteHomeCourses> createState() => _RemoteHomeCoursesState();
}

class _RemoteHomeCoursesState extends State<_RemoteHomeCourses> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CandidateApiCubit>().loadMyCourses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.myCourses;
    final courses = switch (request) {
      RequestSuccess(:final data) => data.items
          .where((course) =>
              (widget.level == null || course.level == widget.level) &&
              course.entitlementStatus == 'active')
          .toList(),
      _ => const <ApiCourseDto>[],
    };
    return _Tab(widget.level == null ? 'mvp.my_learning' : 'dental.myLevel', [
      switch (request) {
        RequestInitial() ||
        RequestLoading() =>
          const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) => _RemoteTabError(
            failure: failure,
            retry: () => context.read<CandidateApiCubit>().loadMyCourses(),
          ),
        RequestSuccess() => _ActiveCourseTiles(courses: courses),
      },
    ]);
  }
}

class _DiscussionCourseLinks extends StatelessWidget {
  const _DiscussionCourseLinks({required this.courses});
  final List<ApiCourseDto> courses;

  @override
  Widget build(BuildContext context) => courses.isEmpty
      ? MedicalEmpty(
          icon: Icons.forum_outlined,
          title: 'dental.noActiveCourses'.tr(),
          message: 'dental.conversationEmptyHint'.tr())
      : Column(
          children: [
            for (final course in courses)
              _Link(course.title, 'dentalConversation', Icons.forum_outlined,
                  localizedTitle: false, params: {'id': course.id}),
          ],
        );
}

class _ActiveCourseTiles extends StatelessWidget {
  const _ActiveCourseTiles({required this.courses});
  final List<ApiCourseDto> courses;

  @override
  Widget build(BuildContext context) => courses.isEmpty
      ? MedicalEmpty(
          icon: Icons.menu_book_outlined,
          title: 'dental.noActiveCourses'.tr(),
          message: 'dental.courseActivationNotice'.tr())
      : Column(
          children: [
            for (final course in courses)
              _Link(course.title, 'dentalModule', Icons.menu_book_outlined,
                  localizedTitle: false,
                  subtitle: 'dental.courseActive'.tr(),
                  params: {'id': course.id}),
          ],
        );
}

class _RemoteTabError extends StatelessWidget {
  const _RemoteTabError({required this.failure, required this.retry});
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

class DentalProfileTab extends StatelessWidget {
  const DentalProfileTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<CandidateCubit>().state;
    return _Tab('medical.account', [
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading(s.name.isEmpty ? 'medical.guest_student'.tr() : s.name),
        if (s.email.isNotEmpty) Text(s.email),
        Text(_status(s.status).tr())
      ])),
      const _Link('dental.edit', 'candidateProfile', Icons.edit_outlined),
      const _Link('dental.verificationStatus', 'verificationStatus',
          Icons.verified_user_outlined),
      const _Link('dental.documentVerification', 'documentVerification',
          Icons.upload_file_outlined),
      const _Link('dental.myLevel', 'myLevel', Icons.layers_outlined),
      const _Link(
          'dental.deviceInfo', 'deviceInfo', Icons.phonelink_lock_outlined),
      const _Link(
          'mvp.account_settings', 'accountSettings', Icons.settings_outlined),
      const _Link(
          'dental.notifications', 'notifications', Icons.notifications_none),
      const _Link('mvp.help_support', 'helpSupport', Icons.help_outline),
    ]);
  }
}

class _Tab extends StatelessWidget {
  const _Tab(this.title, this.children);
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          Text(title.tr(),
              style: context.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.lg),
          for (final child in children) ...[
            child,
            SizedBox(height: AppSpacing.md)
          ]
        ],
      );
}

class _Link extends StatelessWidget {
  const _Link(this.title, this.route, this.icon,
      {this.subtitle, this.params, this.localizedTitle = true});
  final String title;
  final String route;
  final IconData icon;
  final String? subtitle;
  final Map<String, String>? params;
  final bool localizedTitle;
  @override
  Widget build(BuildContext context) => MedicalPanel(
          child: AppListTile(
        title: localizedTitle ? title.tr() : title,
        subtitle: subtitle,
        leading: Icon(icon, color: context.colors.primary),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.pushNamed(route, pathParameters: params ?? {}),
      ));
}

class _Lecture extends StatelessWidget {
  const _Lecture(this.id);
  final String id;
  @override
  Widget build(BuildContext context) {
    for (final m in DentalCatalog.modules) {
      for (final l in m.lectures) {
        if (l.id == id) {
          final seconds =
              context.watch<CandidateCubit>().state.positions[id] ?? 0;
          return _Link(l.title, 'dentalLecture', Icons.play_circle_outline,
              localizedTitle: false,
              subtitle:
                  '${'dental.resumeAt'.tr()} ${Duration(seconds: seconds).inMinutes} ${'mvp.minutes'.tr()}',
              params: {'module': m.id, 'lecture': id});
        }
      }
    }
    return const SizedBox.shrink();
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.level);
  final int level;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<CandidateCubit>().state;
    final lectures = DentalCatalog.modules
        .where((m) => m.level == level && s.canAccessCourse(m))
        .expand((m) => m.lectures)
        .toList();
    final done = lectures.where((l) => s.completed.contains(l.id)).length;
    return MedicalPanel(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MedicalHeading('dental.learningProgress'.tr()),
        SizedBox(height: AppSpacing.sm),
        LinearProgressIndicator(
            value: lectures.isEmpty ? 0 : done / lectures.length),
        SizedBox(height: AppSpacing.sm),
        Text('$done / ${lectures.length} ${'dental.completed'.tr()}')
      ],
    ));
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

String _courseStatus(CandidateState state, DentalModule module) {
  if (state.canAccessCourse(module)) return 'dental.courseActive';
  return switch (state.entitlementStatus(module.id)) {
    CourseEntitlementStatus.expired => 'dental.courseExpired',
    CourseEntitlementStatus.revoked => 'dental.courseRevoked',
    CourseEntitlementStatus.suspended => 'dental.courseSuspended',
    _ => 'dental.courseLocked',
  };
}

String _status(VerificationStatus status) => switch (status) {
      VerificationStatus.unregistered => 'dental.notRegistered',
      VerificationStatus.profileIncomplete => 'dental.profileIncomplete',
      VerificationStatus.notSubmitted => 'dental.notSubmitted',
      VerificationStatus.uploading => 'dental.uploading',
      VerificationStatus.pending => 'dental.pending',
      VerificationStatus.approved => 'dental.approved',
      VerificationStatus.rejected => 'dental.rejected',
      VerificationStatus.blocked => 'dental.blocked',
    };

String _accessTitle(CandidateState s) {
  if (s.device == DeviceStatus.mismatch ||
      s.device == DeviceStatus.resetRequired) {
    return 'dental.deviceMismatch';
  }
  return switch (s.status) {
    VerificationStatus.rejected => 'dental.rejected',
    VerificationStatus.blocked => 'dental.blocked',
    VerificationStatus.pending => 'dental.pending',
    VerificationStatus.profileIncomplete => 'dental.profileIncomplete',
    VerificationStatus.notSubmitted => 'dental.notSubmitted',
    _ => 'dental.accessRestricted',
  };
}

String _accessMessage(CandidateState s) {
  if (s.device == DeviceStatus.mismatch ||
      s.device == DeviceStatus.resetRequired) {
    return 'dental.deviceMismatchHint';
  }
  return switch (s.status) {
    VerificationStatus.rejected => 'dental.rejectedHint',
    VerificationStatus.blocked => 'dental.blockedHint',
    VerificationStatus.pending => 'dental.pendingHint',
    VerificationStatus.profileIncomplete => 'dental.completeProfileHint',
    VerificationStatus.notSubmitted => 'dental.submitHint',
    VerificationStatus.approved when s.level == null =>
      'dental.levelPendingHint',
    _ => 'dental.verificationRequired',
  };
}
