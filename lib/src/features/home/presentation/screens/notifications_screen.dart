import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/profile/presentation/bloc/notification_preferences_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_api_cubit.dart';
import 'package:cources/src/features/dental/domain/dental_catalog.dart';
import 'package:cources/src/features/dental/domain/course_entitlement.dart';
import 'package:cources/src/services/api/api_runtime.dart';

String _entitlementLabel(CourseEntitlementStatus status) => switch (status) {
      CourseEntitlementStatus.active => 'dental.courseActive',
      CourseEntitlementStatus.expired => 'dental.courseExpired',
      CourseEntitlementStatus.revoked => 'dental.courseRevoked',
      CourseEntitlementStatus.suspended => 'dental.courseSuspended',
    };

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return const _RemoteNotifications();
    }
    final candidate = context.watch<CandidateCubit>().state;
    final preferences = context.watch<NotificationPreferencesCubit>().state;
    final hasCandidateItems =
        candidate.status != VerificationStatus.unregistered &&
            ((preferences['verification'] ?? true) ||
                (preferences['lectures'] ?? true));
    final hasCourseItems =
        candidate.entitlements.isNotEmpty && (preferences['lectures'] ?? true);
    final hasGeneralItems = preferences['announcements'] ?? true;
    return MedicalScreen(title: 'medical.notifications'.tr(), children: [
      MedicalPanel(
          child: AppListTile(
              title: 'account.notification_settings'.tr(),
              leading: const Icon(Icons.tune_outlined),
              onTap: () => context.pushNamed('notificationSettings'))),
      Text('mvp.demo_notifications'.tr(), style: context.textTheme.bodySmall),
      if (candidate.status != VerificationStatus.unregistered &&
          (preferences['verification'] ?? true)) ...[
        MedicalPanel(
            child: AppListTile(
                title: candidate.status == VerificationStatus.approved
                    ? 'dental.approved'.tr()
                    : candidate.status == VerificationStatus.rejected
                        ? 'dental.rejected'.tr()
                        : 'dental.pending'.tr(),
                subtitle: candidate.readNotifications.contains('verification')
                    ? 'dental.read'.tr()
                    : 'dental.unread'.tr(),
                leading: const Icon(Icons.verified_user_outlined),
                onTap: () {
                  context
                      .read<CandidateCubit>()
                      .markNotificationRead('verification');
                  context.pushNamed('notificationDetail',
                      pathParameters: {'id': 'verification'});
                })),
      ],
      if (candidate.status != VerificationStatus.unregistered &&
          (preferences['lectures'] ?? true)) ...[
        MedicalPanel(
            child: AppListTile(
                title: 'dental.newLecture'.tr(),
                subtitle: candidate.readNotifications.contains('lecture')
                    ? 'dental.read'.tr()
                    : 'dental.unread'.tr(),
                leading: const Icon(Icons.play_circle_outline),
                onTap: () {
                  context
                      .read<CandidateCubit>()
                      .markNotificationRead('lecture');
                  context.pushNamed('notificationDetail',
                      pathParameters: {'id': 'lecture'});
                })),
      ],
      if (preferences['lectures'] ?? true)
        for (final entry in candidate.entitlements.entries)
          if (DentalCatalog.module(entry.key) case final module?)
            MedicalPanel(
                child: AppListTile(
                    title: module.title,
                    subtitle:
                        '${_entitlementLabel(entry.value.effectiveStatus(DateTime.now())).tr()} · ${(candidate.readNotifications.contains('course_${entry.key}') ? 'dental.read' : 'dental.unread').tr()}',
                    leading: const Icon(Icons.library_books_outlined),
                    onTap: () {
                      context
                          .read<CandidateCubit>()
                          .markNotificationRead('course_${entry.key}');
                      context.pushNamed('notificationDetail',
                          pathParameters: {'id': 'course_${entry.key}'});
                    })),
      if (preferences['announcements'] ?? true)
        MedicalPanel(
            child: AppListTile(
                title: 'medical.notification_title'.tr(),
                subtitle: candidate.readNotifications.contains('welcome')
                    ? 'dental.read'.tr()
                    : 'dental.unread'.tr(),
                leading: const Icon(Icons.menu_book_outlined),
                onTap: () {
                  context
                      .read<CandidateCubit>()
                      .markNotificationRead('welcome');
                  context.pushNamed('notificationDetail',
                      pathParameters: {'id': 'welcome'});
                })),
      if (preferences['announcements'] ?? true)
        MedicalPanel(
            child: AppListTile(
                title: 'mvp.study_tip'.tr(),
                subtitle: candidate.readNotifications.contains('tip')
                    ? 'dental.read'.tr()
                    : 'dental.unread'.tr(),
                leading: const Icon(Icons.lightbulb_outline),
                onTap: () {
                  context.read<CandidateCubit>().markNotificationRead('tip');
                  context.pushNamed('notificationDetail',
                      pathParameters: {'id': 'tip'});
                })),
      if (!hasCandidateItems && !hasCourseItems && !hasGeneralItems)
        MedicalEmpty(
            icon: Icons.notifications_none_outlined,
            title: 'medical.notifications'.tr(),
            message: 'account.no_notifications'.tr()),
    ]);
  }
}

class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteNotificationDetail(id: id);
    }
    if (id.startsWith('course_')) {
      final courseId = id.substring('course_'.length);
      final module = DentalCatalog.module(courseId);
      final entitlement =
          context.watch<CandidateCubit>().state.entitlements[courseId];
      if (module == null || entitlement == null) {
        return MedicalScreen(title: 'medical.notifications'.tr(), children: [
          MedicalEmpty(
              icon: Icons.notifications_off_outlined,
              title: 'mvp.unavailable'.tr(),
              message: 'account.no_notifications'.tr()),
        ]);
      }
      final status = entitlement.effectiveStatus(DateTime.now());
      return MedicalScreen(title: 'medical.notifications'.tr(), children: [
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading(module.title),
          SizedBox(height: AppSpacing.sm),
          Text(_entitlementLabel(status).tr()),
          Text('dental.courseActivationNotice'.tr()),
        ])),
        AppButton(
            label: 'dental.myLevel'.tr(),
            onPressed: () => context
                .pushNamed('dentalModule', pathParameters: {'id': courseId})),
      ]);
    }
    if (id == 'verification' || id == 'lecture') {
      return MedicalScreen(title: 'medical.notifications'.tr(), children: [
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading(id == 'verification'
              ? 'dental.verificationStatus'.tr()
              : 'dental.newLecture'.tr()),
          SizedBox(height: AppSpacing.md),
          Text(id == 'verification'
              ? 'dental.notificationVerificationBody'.tr()
              : 'dental.notificationLectureBody'.tr()),
        ])),
        AppButton(
            label: id == 'verification'
                ? 'dental.verificationStatus'.tr()
                : 'dental.myLevel'.tr(),
            onPressed: () => context.pushNamed(
                id == 'verification' ? 'verificationStatus' : 'myLevel')),
      ]);
    }
    return MedicalScreen(title: 'medical.notifications'.tr(), children: [
      MedicalPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MedicalHeading(id == 'tip'
            ? 'mvp.study_tip'.tr()
            : 'medical.notification_title'.tr()),
        SizedBox(height: AppSpacing.md),
        Text(id == 'tip'
            ? 'mvp.study_tip_body'.tr()
            : 'medical.notification_body'.tr()),
      ])),
      AppButton(
          label: 'mvp.explore_courses'.tr(),
          isFullWidth: true,
          onPressed: () => context.go(AppRoutes.home)),
    ]);
  }
}

class _RemoteNotifications extends StatefulWidget {
  const _RemoteNotifications();
  @override
  State<_RemoteNotifications> createState() => _RemoteNotificationsState();
}

class _RemoteNotificationsState extends State<_RemoteNotifications> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CandidateApiCubit>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.notifications;
    return MedicalScreen(title: 'medical.notifications'.tr(), children: [
      MedicalPanel(
          child: AppListTile(
              title: 'account.notification_settings'.tr(),
              leading: const Icon(Icons.tune_outlined),
              onTap: () => context.pushNamed('notificationSettings'))),
      switch (request) {
        RequestInitial() ||
        RequestLoading() =>
          const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) => _NotificationFailure(
            failure: failure,
            retry: () => context.read<CandidateApiCubit>().loadNotifications(),
          ),
        RequestSuccess(:final data) => data.items.isEmpty
            ? MedicalEmpty(
                icon: Icons.notifications_none_outlined,
                title: 'medical.notifications'.tr(),
                message: 'account.no_notifications'.tr())
            : Column(children: [
                for (final notification in data.items)
                  MedicalPanel(
                      child: AppListTile(
                    title: notification.title,
                    subtitle: notification.read
                        ? 'dental.read'.tr()
                        : 'dental.unread'.tr(),
                    leading: Icon(notification.read
                        ? Icons.notifications_outlined
                        : Icons.notifications_active_outlined),
                    onTap: () => context.pushNamed('notificationDetail',
                        pathParameters: {'id': notification.id}),
                  )),
              ]),
      },
    ]);
  }
}

class _RemoteNotificationDetail extends StatefulWidget {
  const _RemoteNotificationDetail({required this.id});
  final String id;

  @override
  State<_RemoteNotificationDetail> createState() =>
      _RemoteNotificationDetailState();
}

class _RemoteNotificationDetailState extends State<_RemoteNotificationDetail> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    final api = context.read<CandidateApiCubit>();
    await api.loadNotification(widget.id);
    if (!mounted) return;
    final result =
        context.read<CandidateApiCubit>().state.notificationDetails[widget.id];
    if (result case RequestSuccess(:final data) when !data.read) {
      await api.markNotificationRead(widget.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request =
        context.watch<CandidateApiCubit>().state.notificationDetails[widget.id];
    return MedicalScreen(title: 'medical.notifications'.tr(), children: [
      switch (request) {
        null ||
        RequestInitial() ||
        RequestLoading() =>
          const Center(child: CircularProgressIndicator()),
        RequestFailure(:final failure) =>
          _NotificationFailure(failure: failure, retry: _load),
        RequestSuccess(:final data) => MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              MedicalHeading(data.title),
              SizedBox(height: AppSpacing.md),
              Text(data.body),
              SizedBox(height: AppSpacing.md),
              Text(data.read ? 'dental.read'.tr() : 'dental.unread'.tr()),
              Text('dental.notificationTargetSafeNotice'.tr()),
            ]),
          ),
      },
      AppButton(
          label: 'medical.notifications'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.go(AppRoutes.notifications)),
    ]);
  }
}

class _NotificationFailure extends StatelessWidget {
  const _NotificationFailure({required this.failure, required this.retry});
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
