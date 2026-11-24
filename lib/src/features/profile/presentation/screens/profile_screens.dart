import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import '../../../auth/presentation/providers/session_bloc.dart';
import '../../../auth/presentation/widgets/auth_error_banner.dart';
import '../../../../routing/route_access.dart';
import '../../../courses/presentation/bloc/course_bloc.dart';
import '../../../learning/presentation/bloc/learning_bloc.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/profile_cubit.dart';
import '../bloc/candidate_profile_cubit.dart';
import '../../../../services/api/auth_dto.dart';
import '../../../dental/presentation/bloc/candidate_cubit.dart';
import '../../../study/presentation/bloc/study_cubit.dart';
import '../bloc/account_requests_cubit.dart';
import '../../domain/repositories/account_requests_repository.dart';

/// Edits the candidate's location through `PATCH /v1/me`.
///
/// Address, city and country are the only fields that endpoint accepts.
/// Name, email and phone are administrator-owned and shown read-only, so the
/// candidate can see them without being invited to edit what the API refuses.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _country = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  /// Which record the inputs were filled from, so a refresh that arrives
  /// while the candidate is typing does not overwrite their edits.
  String? _filledFrom;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<CandidateProfileCubit>();
    cubit.clearSaveFailure();
    _fill(cubit.state.user);
    if (cubit.state.user == null) unawaited(cubit.load());
  }

  @override
  void dispose() {
    _address.dispose();
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  void _fill(UserDto? user) {
    if (user == null || _filledFrom == user.id) return;
    _filledFrom = user.id;
    final location = user.candidateProfile;
    _address.text = location?.address ?? '';
    _city.text = location?.city ?? '';
    _country.text = location?.country ?? '';
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cubit = context.read<CandidateProfileCubit>();
    // Every field is pre-filled from the server, so sending all three is
    // deliberate: a cleared input means "remove this value" and is sent as
    // an explicit null. `email` and `phone` are never part of the body.
    final saved = await cubit.saveLocation(
      UpdateProfileLocationRequest.replaceAll(
        address: _address.text,
        city: _city.text,
        country: _country.text,
      ),
    );
    if (!mounted || !saved) return;
    showGlobalToast(message: 'auth.profile_updated'.tr(), status: 'success');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateProfileCubit>().state;
    _fill(state.user);
    final loading = state.isSaving;
    final failure = switch (state.save) {
      RequestFailure(:final failure) => apiFailureCopy(failure).message,
      _ => null,
    };

    return MedicalScreen(title: 'mvp.edit_profile'.tr(), children: [
      AuthErrorBanner(message: failure),
      if (state.profile is RequestLoading && state.user == null)
        const MedicalListSkeleton(items: 2)
      else ...[
        if (state.user case final user?) _ReadOnlyIdentity(user: user),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                key: const Key('profile-address'),
                controller: _address,
                enabled: !loading,
                label: 'profile.address'.tr(),
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: AppSpacing.sm),
              AppTextField(
                key: const Key('profile-city'),
                controller: _city,
                enabled: !loading,
                label: 'profile.city'.tr(),
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: AppSpacing.sm),
              AppTextField(
                key: const Key('profile-country'),
                controller: _country,
                enabled: !loading,
                label: 'profile.country'.tr(),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!loading) unawaited(_save());
                },
              ),
            ],
          ),
        ),
        AppButton(
          key: const Key('profile-save'),
          label: 'mvp.save_changes'.tr(),
          isFullWidth: true,
          isLoading: loading,
          onPressed: loading ? null : () => unawaited(_save()),
        ),
        Text(
          'profile.locationOnlyNotice'.tr(),
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ]);
  }
}

/// Name, email and phone as `GET /v1/me` reports them. Read-only: the API
/// has no route that lets a candidate change any of the three.
class _ReadOnlyIdentity extends StatelessWidget {
  const _ReadOnlyIdentity({required this.user});

  final UserDto user;

  @override
  Widget build(BuildContext context) => MedicalPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MedicalHeading(user.name),
            Text(user.email, style: context.textTheme.bodySmall),
            if (user.phone case final phone?)
              Text(
                '${'dental.phone'.tr()}: $phone',
                style: context.textTheme.bodySmall,
              ),
            SizedBox(height: AppSpacing.xs),
            Text(
              'profile.identityReadOnly'.tr(),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
}

/// When the candidate last replaced the academy-issued password.
///
/// Reads `password_changed_at` from `GET /v1/me`; falls back to the generic
/// subtitle while the record is still loading or if the call failed.
String _passwordChangedSubtitle(BuildContext context) {
  final user = context.watch<CandidateProfileCubit>().state.user;
  if (user == null) return 'auth.change_password_subtitle'.tr();
  final changedAt = user.passwordChangedAt;
  if (changedAt == null) return 'profile.passwordNeverChanged'.tr();
  return 'profile.passwordChangedAt'.tr(
    args: [
      MaterialLocalizations.of(context).formatMediumDate(changedAt.toLocal()),
    ],
  );
}

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionBloc>().state;
    final user = session.userOrNull;
    final verificationLabel = switch (user?.emailVerified) {
      true => 'auth.email_verified'.tr(),
      false => 'auth.email_unverified'.tr(),
      null => 'auth.email_verification_unknown'.tr(),
    };
    final verificationColor = switch (user?.emailVerified) {
      true => context.appColors.success,
      false => context.colors.error,
      null => context.colors.onSurfaceVariant,
    };

    return MedicalScreen(title: 'mvp.account_settings'.tr(), children: [
      if (user != null)
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading((user.name?.trim().isNotEmpty ?? false)
              ? user.name!
              : 'medical.guest_student'.tr()),
          Text(user.email),
          SizedBox(height: AppSpacing.xs),
          Text(
            verificationLabel,
            style: context.textTheme.bodySmall?.copyWith(
              color: verificationColor,
            ),
          ),
        ])),
      if (user?.requiresEmailVerification ?? false)
        MedicalPanel(
            child: AppListTile(
                title: 'auth.verify_email_title'.tr(),
                subtitle: 'auth.verify_email_required'.tr(),
                leading: const Icon(Icons.mark_email_unread_outlined),
                onTap: () => context.push(
                      Uri(
                        path: AppRoutes.verifyEmail,
                        queryParameters: {
                          'email': user!.email,
                          'from': AppRoutes.accountSettings,
                        },
                      ).toString(),
                    ))),
      // MedicalPanel(
      //     child: AppListTile(
      //         title: 'dental.profileCompletion'.tr(),
      //         leading: const Icon(Icons.badge_outlined),
      //         onTap: () => context.pushNamed('editProfile'))),
      // MedicalPanel(
      //     child: AppListTile(
      //         title: 'dental.deviceInfo'.tr(),
      //         leading: const Icon(Icons.phonelink_lock_outlined),
      //         onTap: () => context.pushNamed('deviceInfo'))),
      MedicalPanel(
          child: AppListTile(
              title: 'account.about'.tr(),
              leading: const Icon(Icons.info_outline),
              onTap: () => context.pushNamed('about'))),
      MedicalPanel(
          child: AppListTile(
              title: 'auth.change_password_title'.tr(),
              // `password_changed_at` from `GET /v1/me`: a null value means
              // the academy-issued password is still in use.
              subtitle: _passwordChangedSubtitle(context),
              leading: const Icon(Icons.lock_reset_outlined),
              onTap: () => context.pushNamed('updatePassword'))),
      MedicalPanel(
          child: AppListTile(
              title: 'mvp.view_onboarding'.tr(),
              subtitle: 'mvp.view_onboarding_subtitle'.tr(),
              leading: const Icon(Icons.auto_stories_outlined),
              onTap: () => context.push(
                    Uri(
                      path: AppRoutes.onboarding,
                      queryParameters: {
                        'replay': '1',
                        'from': AppRoutes.accountSettings,
                      },
                    ).toString(),
                  ))),
      MedicalPanel(
          child: AppListTile(
              title: 'mvp.logout'.tr(),
              leading: const Icon(Icons.logout),
              onTap: () async {
                final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                            title: Text('mvp.logout'.tr()),
                            content: Text('mvp.logout_confirm'.tr()),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: Text('mvp.cancel'.tr())),
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: Text('mvp.logout'.tr()))
                            ]));
                if (confirmed != true || !context.mounted) return;
                context.read<LearningBloc>().add(const LearningSessionReset());
                context.read<CourseBloc>().add(const CourseSessionReset());
                context.read<ProfileCubit>().reset();
                context.read<CandidateCubit>().reset();
                context.read<StudyCubit>().reset();
                final session = context.read<SessionBloc>().state;
                if (session.isAuthenticated ||
                    session.isEmailUnverified ||
                    // Clears the stored guest choice as well.
                    session.isGuest) {
                  context
                      .read<SessionBloc>()
                      .add(const SessionLogoutRequested());
                }
                context.go(AppRoutes.login);
              })),
    ]);
  }
}

class AuthRequiredScreen extends StatelessWidget {
  const AuthRequiredScreen({super.key});

  void _continueAsGuest(BuildContext context) {
    // Browsing without an account is a real session state, so record it:
    // otherwise the next gated route bounces the visitor straight back here.
    context.read<SessionBloc>().add(const SessionGuestRequested());
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Uri _signInUri(BuildContext context) {
    final query = GoRouterState.of(context).uri.queryParameters;
    final from = query['from'];
    final expired = query['expired'] == '1';
    if (from != null && RouteAccess.isSafeReturnLocation(from)) {
      return RouteAccess.loginUri(from, sessionExpired: expired);
    }
    return Uri(
      path: AppRoutes.login,
      queryParameters: expired ? const {'session': 'expired'} : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IconButton(
                      key: const Key('auth-required-back'),
                      tooltip:
                          MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => _continueAsGuest(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      iconSize: 20,
                    ),
                  ),
                  Text(
                    'mvp.sign_in_to_sync'.tr(),
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 72,
                          color: cs.primary,
                        ),
                        SizedBox(height: AppSpacing.lg),
                        Text(
                          'mvp.account_required'.tr(),
                          textAlign: TextAlign.center,
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          'mvp.account_required_body'.tr(),
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xl),
                        AppButton(
                          key: const Key('auth-required-sign-in'),
                          label: 'medical.sign_in'.tr(),
                          isFullWidth: true,
                          height: ButtonSize.large,
                          onPressed: () =>
                              context.push(_signInUri(context).toString()),
                        ),
                        SizedBox(height: AppSpacing.md),
                        AppTextButton(
                          key: const Key('auth-required-guest'),
                          label: 'mvp.continue_guest'.tr(),
                          onPressed: () => _continueAsGuest(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LearningStatsScreen extends StatelessWidget {
  const LearningStatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<LearningBloc>().state;
    final courses = context.read<CourseBloc>().state.courses;
    final completed = courses.where(state.certificateEligible).length;
    final lessons = state.completedLessons.values
        .fold<int>(0, (sum, set) => sum + set.length);
    return MedicalScreen(title: 'mvp.learning_stats'.tr(), children: [
      MedicalPanel(
          child: Column(children: [
        MedicalHeading('mvp.enrolled_courses'.tr()),
        Text('${state.enrolledIds.length}',
            style: context.textTheme.headlineMedium)
      ])),
      MedicalPanel(
          child: Column(children: [
        MedicalHeading('mvp.lessons_completed'.tr()),
        Text('$lessons', style: context.textTheme.headlineMedium)
      ])),
      MedicalPanel(
          child: Column(children: [
        MedicalHeading('mvp.eligible_certificates'.tr()),
        Text('$completed', style: context.textTheme.headlineMedium)
      ])),
      Text('mvp.demo_profile_notice'.tr(), style: context.textTheme.bodySmall),
    ]);
  }
}

class PurchaseHistoryScreen extends StatelessWidget {
  const PurchaseHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<LearningBloc>().state;
    final courses = context.read<CourseBloc>().state.courses;
    return MedicalScreen(title: 'mvp.purchase_history'.tr(), children: [
      Text('mvp.mock_payment_notice'.tr(), style: context.textTheme.bodySmall),
      if (state.purchases.isEmpty)
        MedicalEmpty(
            icon: Icons.receipt_long_outlined,
            title: 'mvp.no_purchases'.tr(),
            message: 'mvp.no_purchases_body'.tr()),
      for (final purchase in state.purchases)
        MedicalPanel(
            child: AppListTile(
                title: courses
                        .where((c) => c.id == purchase.courseId)
                        .firstOrNull
                        ?.title ??
                    purchase.courseId,
                subtitle:
                    '\$${purchase.price} DEMO · ${purchase.placedAt.year}-${purchase.placedAt.month.toString().padLeft(2, '0')}-${purchase.placedAt.day.toString().padLeft(2, '0')}',
                leading: const Icon(Icons.receipt_outlined),
                onTap: () => context.pushNamed('curriculum',
                    pathParameters: {'id': purchase.courseId}))),
    ]);
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'mvp.help_support'.tr(), children: [
        MedicalPanel(
            child: AppListTile(
                title: 'account.about'.tr(),
                leading: const Icon(Icons.info_outline),
                onTap: () => context.pushNamed('about'))),
        MedicalPanel(
            child: AppListTile(
                title: 'mvp.faq'.tr(),
                leading: const Icon(Icons.help_outline),
                onTap: () => context.pushNamed('faq'))),
        MedicalPanel(
            child: AppListTile(
                title: 'mvp.contact_support'.tr(),
                leading: const Icon(Icons.mail_outline),
                onTap: () => context.pushNamed('contactSupport'))),
      ]);
}

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'mvp.faq'.tr(), children: [
        for (final item in [
          ('dental.faqAccess'.tr(), 'dental.faqAccessAnswer'.tr()),
          ('dental.faqDocument'.tr(), 'dental.faqDocumentAnswer'.tr()),
          ('dental.faqDevice'.tr(), 'dental.faqDeviceAnswer'.tr()),
          ('dental.faqVideo'.tr(), 'dental.faqVideoAnswer'.tr()),
        ])
          MedicalPanel(
              child: ExpansionTile(title: Text(item.$1), children: [
            Padding(
                padding: EdgeInsets.all(AppSpacing.md), child: Text(item.$2))
          ])),
      ]);
}

class ContactSupportScreen extends StatefulWidget {
  const ContactSupportScreen(
      {super.key,
      this.deletionRequest = false,
      this.deviceResetRequest = false});
  final bool deletionRequest;
  final bool deviceResetRequest;
  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  late final TextEditingController controller;
  @override
  void initState() {
    super.initState();
    context.read<AccountRequestsCubit>().clear();
    controller = TextEditingController(
        text: widget.deletionRequest
            ? 'account.delete_request_text'.tr()
            : widget.deviceResetRequest
                ? 'account.device_reset_request_text'.tr()
                : null);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<AccountRequestsCubit>();
    final request = requests.state;
    final loading = request is RequestLoading<AccountRequestReceipt>;
    final receipt =
        request is RequestSuccess<AccountRequestReceipt> ? request.data : null;
    final submitted = receipt != null;
    return MedicalScreen(title: 'mvp.contact_support'.tr(), children: [
      if (submitted)
        MedicalEmpty(
            icon: Icons.check_circle_outline,
            title: (receipt.isDemo
                    ? 'mvp.demo_request_saved'
                    : 'mvp.support_request_sent')
                .tr(),
            message: [
              (receipt.isDemo
                      ? 'mvp.no_support_backend'
                      : 'mvp.support_request_review')
                  .tr(),
              if (receipt.requestId case final id?)
                '${'mvp.requestId'.tr()}: $id',
              if (!receipt.isDemo)
                '${'mvp.requestStatus'.tr()}: ${receipt.status}',
            ].join('\n'))
      else ...[
        if (requests.demo)
          Text('mvp.no_support_backend'.tr(),
              style: context.textTheme.bodySmall),
        if (request case RequestFailure<AccountRequestReceipt>(:final failure))
          MedicalEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'mvp.support_request_failed'.tr(),
              message: failure.message),
        AppTextField(
            controller: controller,
            label: 'mvp.your_message'.tr(),
            enabled: !loading,
            maxLines: 5),
        AppButton(
            label: (requests.demo
                    ? 'mvp.save_demo_request'
                    : 'mvp.send_support_request')
                .tr(),
            isLoading: loading,
            isFullWidth: true,
            onPressed: loading ? null : _submit),
      ],
    ]);
  }

  void _submit() {
    final message = controller.text.trim();
    if (message.isEmpty) {
      showGlobalToast(message: 'mvp.message_required'.tr(), status: 'error');
      return;
    }
    final requests = context.read<AccountRequestsCubit>();
    if (widget.deviceResetRequest) {
      requests.requestDeviceReset(message);
    } else {
      requests.submitSupport(
          widget.deletionRequest ? 'account_deletion_request' : 'support',
          message);
    }
  }
}
