import 'package:flutter/gestures.dart';

import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';

import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_page_shell.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _devicePolicyAcknowledged = false;
  bool _termsAccepted = false;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.terms);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.privacy);
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _withFrom(String path) {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    if (from == null || from.isEmpty) return path;
    return Uri(path: path, queryParameters: {'from': from}).toString();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_devicePolicyAcknowledged || !_termsAccepted) return;

    context.read<AuthBloc>().add(
          SignUpRequested(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select((AuthBloc bloc) => bloc.state.isLoadingFor(
          AuthOperation.signup,
        ));
    final failure = switch (context.watch<AuthBloc>().state) {
      AuthFailure(operation: AuthOperation.signup, :final failure) =>
        authFailureMessage(failure, AuthOperation.signup),
      _ => null,
    };
    final canSubmit = !loading && _devicePolicyAcknowledged && _termsAccepted;
    final linkStyle = context.textTheme.bodyMedium?.copyWith(
      color: context.colors.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: context.colors.primary,
    );

    return PopScope(
        canPop: false,
        child: AuthPageShell(
          showBrandHeader: true,
          fallbackLocation: AppRoutes.login,
          onBack: () => context.go(_withFrom(AppRoutes.login)),
          child: BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, next) =>
                next is AuthFailure || next is AuthSuccess,
            listener: (context, state) {
              if (state
                  case AuthFailure(
                    operation: AuthOperation.signup,
                    :final failure,
                  )) {
                showGlobalToast(
                  message: authFailureMessage(failure, AuthOperation.signup),
                  status: 'error',
                );
              } else if (state
                  case AuthSuccess(
                    operation: AuthOperation.signup,
                  )) {
                final from =
                    GoRouterState.of(context).uri.queryParameters['from'];
                if (from != null && from.isNotEmpty) {
                  context.go(from);
                } else {
                  context.go(AppRoutes.home);
                }
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'auth.create_account'.tr(),
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.6,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'auth.sign_up_subtitle'.tr(),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                AuthErrorBanner(message: failure),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _nameController,
                        enabled: !loading,
                        label: 'auth.name'.tr(),
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.name,
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        validator: AuthValidators.name,
                      ),
                      SizedBox(height: AppSpacing.ms),
                      AppTextField(
                        controller: _emailController,
                        enabled: !loading,
                        label: 'auth.email'.tr(),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.email_outlined),
                        validator: AuthValidators.email,
                      ),
                      SizedBox(height: AppSpacing.ms),
                      AppTextField(
                        controller: _passwordController,
                        enabled: !loading,
                        label: 'auth.password'.tr(),
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'medical.toggle_password'.tr(),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        validator: AuthValidators.newPassword,
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        'auth.password_requirements'.tr(),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: AppSpacing.ms),
                      AppTextField(
                        controller: _confirmPasswordController,
                        enabled: !loading,
                        label: 'auth.confirm_password'.tr(),
                        obscureText: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'medical.toggle_password'.tr(),
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                        ),
                        validator: (value) => AuthValidators.confirmPassword(
                          value,
                          _passwordController.text,
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      _ConsentTile(
                        value: _devicePolicyAcknowledged,
                        enabled: !loading,
                        onChanged: (value) => setState(
                          () => _devicePolicyAcknowledged = value,
                        ),
                        title: Text(
                          'dental.acknowledge'.tr(),
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                        subtitle: Text(
                          'dental.oneDeviceBody'.tr(),
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      _ConsentTile(
                        value: _termsAccepted,
                        enabled: !loading,
                        onChanged: (value) => setState(
                          () => _termsAccepted = value,
                        ),
                        title: Text.rich(
                          TextSpan(
                            style: context.textTheme.bodyMedium?.copyWith(
                              height: 1.45,
                            ),
                            children: [
                              TextSpan(text: 'auth.terms_agree_prefix'.tr()),
                              TextSpan(
                                text: 'auth.terms_of_use'.tr(),
                                style: linkStyle,
                                recognizer: _termsRecognizer,
                              ),
                              TextSpan(text: 'auth.terms_and'.tr()),
                              TextSpan(
                                text: 'auth.privacy_policy'.tr(),
                                style: linkStyle,
                                recognizer: _privacyRecognizer,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      AppButton(
                        key: const Key('signup-submit'),
                        label: 'auth.create_account_button'.tr(),
                        isLoading: loading,
                        onPressed: canSubmit ? _submit : null,
                        height: ButtonSize.large,
                        isFullWidth: true,
                      ),
                      SizedBox(height: AppSpacing.xs),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => context.push(_withFrom(AppRoutes.login)),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'auth.already_have_account'.tr(),
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                              TextSpan(
                                text: 'auth.sign_in'.tr(),
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.value,
    required this.enabled,
    required this.onChanged,
    required this.title,
    this.subtitle,
  });

  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final Widget title;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;

    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: enabled,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? () => onChanged(!value) : null,
            borderRadius: AppBorders.md,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: AppSpacing.xxs),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: value,
                        onChanged:
                            enabled ? (next) => onChanged(next ?? false) : null,
                        activeColor: cs.primary,
                        checkColor: cs.onPrimary,
                        side: const BorderSide(
                            color: Color(0xFF7C8A99), width: 1.5),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppBorders.xs,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.ms),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DefaultTextStyle.merge(
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurface,
                          ),
                          child: title,
                        ),
                        if (subtitle != null) ...[
                          SizedBox(height: AppSpacing.xxs),
                          DefaultTextStyle.merge(
                            style: context.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            child: subtitle!,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
