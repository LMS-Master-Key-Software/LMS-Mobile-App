import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/config/delivered_features.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/my_learning_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/announcements_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/academy_shared.dart';
import 'package:cources/src/features/dental/presentation/screens/my_learning_screen.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/features/profile/presentation/widgets/profile_preferences_section.dart';
import 'package:cources/src/features/profile/presentation/widgets/candidate_profile_panel.dart';

// The navigation tabs read `GET /v1/my-levels` only.
//
// `GET /v1/candidate/courses` (via CandidateApiCubit) and the local
// `DentalCatalog` were the previous sources here. Both are gone: the level
// tree is the single source of truth, and it is the only path that reaches
// LevelDetailsScreen and its idempotent `POST /v1/levels/{id}/start`.
//
// `CandidateCubit` is still read, but only for the candidate's verification /
// device state — never for course content.

class DentalHomeTab extends StatelessWidget {
  const DentalHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final candidate = context.watch<CandidateCubit>().state;

    // Verification / device state still gates the whole tab. That is account
    // state from CandidateCubit, not course content.
    if (!_candidateReady(candidate)) {
      return _Tab(null, [
        MedicalEmpty(
          icon: Icons.lock_outline,
          title: _accessTitle(candidate).tr(),
          message: _accessMessage(candidate).tr(),
          action: AppButton(
            label: 'mvp.help_support'.tr(),
            onPressed: () => context.pushNamed('helpSupport'),
          ),
        ),
      ]);
    }

    return _Tab(null, [
      MedicalHeading('dental.continueLearning'.tr()),
      const _HomeLevelSummary(),
      AppButton(
        key: const Key('home-open-learning'),
        label: 'dental.openLibrary'.tr(),
        isFullWidth: true,
        onPressed: () =>
            context.read<CourseBloc>().add(const CourseTabChanged(1)),
      ),
    ]);
  }
}

/// Compact level list for the home tab, from `GET /v1/my-levels`.
///
/// Every row opens [LevelDetailsScreen], which starts the level.
class _HomeLevelSummary extends StatefulWidget {
  const _HomeLevelSummary();

  @override
  State<_HomeLevelSummary> createState() => _HomeLevelSummaryState();
}

class _HomeLevelSummaryState extends State<_HomeLevelSummary> {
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
    return academyState<List<LevelDto>>(
      cubit.state,
      onRetry: cubit.load,
      loading: const _TabSkeleton(),
      success: (levels) {
        if (levels.isEmpty) {
          return MedicalEmpty(
            icon: Icons.school_outlined,
            title: 'dental.notAssigned'.tr(),
            message: 'dental.levelPendingHint'.tr(),
          );
        }
        return Column(
          children: [
            for (final level in levels) _LevelLink(level: level),
          ],
        );
      },
    );
  }
}

/// One level row. Tapping it opens the level, which issues the idempotent
/// `POST /v1/levels/{id}/start`.
class _LevelLink extends StatelessWidget {
  const _LevelLink({required this.level});

  final LevelDto level;

  @override
  Widget build(BuildContext context) => _Link(
        level.title,
        'levelDetails',
        level.locked ? Icons.lock_outline : Icons.layers_outlined,
        localizedTitle: false,
        subtitle:
            level.locked ? lockMessage(level.lockReason) : level.description,
        onTap: () => context.pushNamed(
          'levelDetails',
          pathParameters: {'level': level.id},
        ),
      );
}

/// The learning tab is the level tree itself, so there is exactly one
/// learning surface in the app.
class DentalLearningTab extends StatelessWidget {
  const DentalLearningTab({super.key});

  @override
  Widget build(BuildContext context) {
    final candidate = context.watch<CandidateCubit>().state;
    if (!_candidateReady(candidate)) {
      return _Tab('mvp.my_learning', [
        MedicalEmpty(
          icon: Icons.lock_outline,
          title: _accessTitle(candidate).tr(),
          message: _accessMessage(candidate).tr(),
          action: AppButton(
            label: 'mvp.help_support'.tr(),
            onPressed: () => context.pushNamed('helpSupport'),
          ),
        ),
      ]);
    }
    return const _Tab(null, [AcademyLearningView(showHeading: true)]);
  }
}

/// Discussions are scoped to modules, so the module list comes from the level
/// tree rather than from `/v1/candidate/courses`.
class DentalDiscussionsTab extends StatelessWidget {
  const DentalDiscussionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final candidate = context.watch<CandidateCubit>().state;
    if (!_candidateReady(candidate)) {
      return _Tab('dental.discussions', [
        MedicalEmpty(
          icon: Icons.forum_outlined,
          title: _accessTitle(candidate).tr(),
          message: _accessMessage(candidate).tr(),
        ),
      ]);
    }
    return const _Tab('dental.discussions', [
      _AnnouncementsSection(),
      _DiscussionModules(),
    ]);
  }
}

/// Read-only academy announcements.
///
/// The endpoint is not delivered yet, so the repository answers with an empty
/// list and this renders its empty state. Nothing here is invented: when the
/// API goes live the same widget shows real cards with no change.
class _AnnouncementsSection extends StatefulWidget {
  const _AnnouncementsSection();

  @override
  State<_AnnouncementsSection> createState() => _AnnouncementsSectionState();
}

class _AnnouncementsSectionState extends State<_AnnouncementsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<AnnouncementsCubit>().load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AnnouncementsCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MedicalHeading('dental.announcements'.tr()),
        SizedBox(height: AppSpacing.sm),
        academyState<List<AnnouncementDto>>(
          cubit.state,
          onRetry: cubit.load,
          loading: const _TabSkeleton(),
          success: (announcements) => announcements.isEmpty
              ? MedicalEmpty(
                  key: const Key('announcements-empty'),
                  icon: Icons.campaign_outlined,
                  title: 'dental.noAnnouncements'.tr(),
                  message: 'dental.announcementsEmptyHint'.tr(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, announcement) in announcements.indexed)
                      StaggeredEntrance(
                        index: index,
                        child: _AnnouncementCard(announcement: announcement),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Title, date and a content snippet. Read-only by design: there is no tap
/// target, because the client asked for an announcement board, not a thread.
class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.announcement});

  final AnnouncementDto announcement;

  /// Keeps a long body to a readable preview without cutting mid-word.
  static const int _snippetLength = 140;

  String? get _snippet {
    final body = announcement.body?.trim();
    if (body == null || body.isEmpty) return null;
    if (body.length <= _snippetLength) return body;
    final cut = body.lastIndexOf(' ', _snippetLength);
    return '${body.substring(0, cut <= 0 ? _snippetLength : cut)}…';
  }

  @override
  Widget build(BuildContext context) {
    final snippet = _snippet;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: MedicalPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.campaign_outlined, color: context.colors.primary),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    announcement.title,
                    style: context.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            if (announcement.publishedAt case final published?) ...[
              SizedBox(height: AppSpacing.xs),
              Text(
                DateFormat.yMMMMd(context.locale.toString())
                    .format(published.toLocal()),
                style: context.textTheme.bodySmall
                    ?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ],
            if (snippet != null) ...[
              SizedBox(height: AppSpacing.sm),
              Text(snippet, style: context.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiscussionModules extends StatefulWidget {
  const _DiscussionModules();

  @override
  State<_DiscussionModules> createState() => _DiscussionModulesState();
}

class _DiscussionModulesState extends State<_DiscussionModules> {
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
    return academyState<List<LevelDto>>(
      cubit.state,
      onRetry: cubit.load,
      loading: const _TabSkeleton(),
      success: (levels) {
        final modules = [
          for (final level in levels)
            if (!level.locked)
              for (final module in level.modules)
                if (!module.locked) module,
        ];
        if (modules.isEmpty) {
          return MedicalEmpty(
            icon: Icons.forum_outlined,
            title: 'dental.discussions'.tr(),
            message: 'dental.askEmptyHintReadOnly'.tr(),
          );
        }
        // The discussions endpoints are not delivered yet, so the links stay
        // hidden in release instead of leading to a dead route.
        if (!DeliveredFeatures.undeliveredVisible) {
          return MedicalEmpty(
            icon: Icons.forum_outlined,
            title: 'dental.discussions'.tr(),
            message: 'mvp.unavailable'.tr(),
          );
        }
        return Column(
          children: [
            for (final module in modules)
              _Link(
                module.title,
                'moduleDiscussions',
                Icons.question_answer_outlined,
                localizedTitle: false,
                subtitle: 'dental.discussions'.tr(),
                params: {'module': module.id},
              ),
          ],
        );
      },
    );
  }
}

class DentalProfileTab extends StatelessWidget {
  const DentalProfileTab({super.key});
  @override
  Widget build(BuildContext context) {
    return _Tab('medical.account', [
      // `GET /v1/me`: name, email, phone, status and the candidate's
      // location. The old panel read `CandidateCubit`, which the real API
      // never populates, so it always showed "Guest student".
      const CandidateProfilePanel(),
      const ProfilePreferencesSection(),
      const _Link('dental.edit', 'editProfile', Icons.edit_outlined),
      _Link('dental.myLearning', 'academyLearning', Icons.layers_outlined,
          onTap: () => context.pushNamed('academyLearning')),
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

  /// Translation key for the tab heading. `null` renders no heading.
  final String? title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          if (title case final heading?) ...[
            Text(heading.tr(),
                style: context.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            SizedBox(height: AppSpacing.lg),
          ],
          for (var index = 0; index < children.length; index++) ...[
            StaggeredEntrance(index: index, child: children[index]),
            SizedBox(height: AppSpacing.md)
          ]
        ],
      );
}

class _Link extends StatelessWidget {
  const _Link(this.title, this.route, this.icon,
      {this.subtitle, this.params, this.localizedTitle = true, this.onTap});
  final String title;
  final String route;
  final IconData icon;
  final String? subtitle;
  final Map<String, String>? params;
  final bool localizedTitle;

  /// Overrides the named-route push when the destination needs a computed
  /// argument.
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => PressableScale(
        child: MedicalPanel(
            child: AppListTile(
          title: localizedTitle ? title.tr() : title,
          subtitle: subtitle,
          leading: Icon(icon, color: context.colors.primary),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap ??
              () => context.pushNamed(route, pathParameters: params ?? {}),
        )),
      );
}

class _TabSkeleton extends StatelessWidget {
  const _TabSkeleton();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.surfaceContainerHighest;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        );
    return AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < 3; index++) ...[
            MedicalPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(double.infinity, 14),
                  SizedBox(height: AppSpacing.sm),
                  bar(190, 11),
                  SizedBox(height: AppSpacing.xs),
                  bar(120, 10),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

/// Whether the candidate's account state allows any content at all.
///
/// Verification and device binding only — the level tree owns everything
/// about what content exists.
bool _candidateReady(CandidateState s) =>
    // Against the real API this state is never populated: the endpoints that
    // feed it are not delivered. `AuthGate` (`GET /v1/me`) is the gate, and
    // `/v1/my-levels` already returns only what the candidate may see.
    !DeliveredFeatures.candidateStateBlocks ||
    (s.status == VerificationStatus.approved &&
        s.device != DeviceStatus.mismatch &&
        s.device != DeviceStatus.resetRequired);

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
