import 'package:cources/src/imports/imports.dart';
import '../../../courses/presentation/bloc/course_bloc.dart';
import '../../../courses/domain/entities/medical_course.dart';
import '../../domain/entities/learning_records.dart';
import '../bloc/learning_bloc.dart';
import '../widgets/medical_ui.dart';

MedicalCourse? _course(BuildContext context, String id) {
  for (final item in context.read<CourseBloc>().state.courses) {
    if (item.id == id) return item;
  }
  return null;
}

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final course = _course(context, courseId);
    if (course == null) {
      return MedicalScreen(title: 'mvp.checkout'.tr(), children: [
        MedicalEmpty(
            icon: Icons.error_outline,
            title: 'mvp.unavailable'.tr(),
            message: 'mvp.course_unavailable'.tr())
      ]);
    }
    final hasAccess =
        context.select((LearningBloc bloc) => bloc.state.hasAccess(courseId));
    return MedicalScreen(
        title: 'mvp.checkout'.tr(),
        bottom: AppButton(
          label: hasAccess
              ? 'mvp.open_learning'.tr()
              : course.isFree
                  ? 'mvp.enroll_free'.tr()
                  : 'mvp.continue_payment'.tr(),
          isFullWidth: true,
          onPressed: () {
            if (hasAccess) {
              context.pushNamed('curriculum', pathParameters: {'id': courseId});
            } else if (course.isFree) {
              context
                  .read<LearningBloc>()
                  .add(FreeEnrollmentRequested(courseId));
              context.pushNamed('curriculum', pathParameters: {'id': courseId});
            } else {
              context
                  .pushNamed('paymentMethod', pathParameters: {'id': courseId});
            }
          },
        ),
        children: [
          if (hasAccess)
            MedicalPanel(
                child: Text(course.isFree
                    ? 'mvp.already_enrolled'.tr()
                    : 'mvp.already_purchased'.tr())),
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                MedicalHeading('mvp.order_summary'.tr()),
                SizedBox(height: AppSpacing.md),
                Text(course.title, style: context.textTheme.titleMedium),
                SizedBox(height: AppSpacing.sm),
                Text(course.instructor),
                SizedBox(height: AppSpacing.md),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('mvp.total'.tr()),
                      Text(
                          course.isFree
                              ? 'mvp.free'.tr()
                              : '\$${course.price} DEMO',
                          style: context.textTheme.titleLarge?.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.w700))
                    ]),
              ])),
          Text('mvp.mock_payment_notice'.tr(),
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant)),
        ]);
  }
}

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key, required this.courseId});
  final String courseId;
  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  DemoPaymentOutcome selected = DemoPaymentOutcome.success;
  @override
  Widget build(BuildContext context) {
    final options = [
      (DemoPaymentOutcome.success, 'mvp.demo_success'.tr()),
      (DemoPaymentOutcome.failure, 'mvp.demo_failure'.tr()),
      (DemoPaymentOutcome.cancelled, 'mvp.demo_cancellation'.tr()),
    ];
    return MedicalScreen(
        title: 'mvp.payment_method'.tr(),
        bottom: AppButton(
            label: 'mvp.process_demo_payment'.tr(),
            isFullWidth: true,
            onPressed: () => context.pushNamed('paymentProcessing',
                    pathParameters: {
                      'id': widget.courseId,
                      'outcome': selected.name
                    })),
        children: [
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                MedicalHeading('mvp.choose_demo_outcome'.tr()),
                SizedBox(height: AppSpacing.sm),
                Text('mvp.no_card_details'.tr(),
                    style: context.textTheme.bodySmall),
                for (final option in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option.$2),
                    leading: Icon(
                        selected == option.$1
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: context.colors.primary),
                    onTap: () => setState(() => selected = option.$1),
                  ),
              ])),
        ]);
  }
}

class PaymentProcessingScreen extends StatefulWidget {
  const PaymentProcessingScreen(
      {super.key, required this.courseId, required this.outcome});
  final String courseId;
  final String outcome;
  @override
  State<PaymentProcessingScreen> createState() =>
      _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final course = _course(context, widget.courseId);
      if (course == null) return;
      final outcome = DemoPaymentOutcome.values.firstWhere(
          (value) => value.name == widget.outcome,
          orElse: () => DemoPaymentOutcome.failure);
      context
          .read<LearningBloc>()
          .add(DemoPaymentRequested(course.id, course.price, outcome));
    });
  }

  @override
  Widget build(BuildContext context) => BlocListener<LearningBloc,
          LearningState>(
      listenWhen: (previous, current) =>
          !identical(previous, current) && current.lastPayment != null,
      listener: (context, state) => context.pushReplacementNamed(
          'paymentResult',
          pathParameters: {'id': widget.courseId}),
      child: MedicalScreen(title: 'mvp.payment_processing'.tr(), children: [
        SizedBox(height: AppSpacing.xxxl),
        Center(child: CircularProgressIndicator(color: context.colors.primary)),
        SizedBox(height: AppSpacing.lg),
        Center(
            child:
                Text('mvp.demo_processing'.tr(), textAlign: TextAlign.center)),
      ]));
}

class PaymentResultScreen extends StatelessWidget {
  const PaymentResultScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final outcome =
        context.select((LearningBloc bloc) => bloc.state.lastPayment) ??
            DemoPaymentOutcome.failure;
    final (icon, title, body) = switch (outcome) {
      DemoPaymentOutcome.success => (
          Icons.check_circle_outline,
          'mvp.payment_success'.tr(),
          'mvp.demo_access_granted'.tr()
        ),
      DemoPaymentOutcome.failure => (
          Icons.error_outline,
          'mvp.payment_failure'.tr(),
          'mvp.demo_failure_body'.tr()
        ),
      DemoPaymentOutcome.cancelled => (
          Icons.cancel_outlined,
          'mvp.payment_cancelled'.tr(),
          'mvp.demo_cancelled_body'.tr()
        ),
      DemoPaymentOutcome.alreadyPurchased => (
          Icons.verified_outlined,
          'mvp.already_purchased'.tr(),
          'mvp.already_access'.tr()
        ),
    };
    final success = outcome == DemoPaymentOutcome.success ||
        outcome == DemoPaymentOutcome.alreadyPurchased;
    return MedicalScreen(title: 'mvp.demo_payment'.tr(), children: [
      SizedBox(height: AppSpacing.xxxl),
      MedicalEmpty(icon: icon, title: title, message: body),
      AppButton(
          label: success ? 'mvp.open_learning'.tr() : 'mvp.retry_payment'.tr(),
          isFullWidth: true,
          onPressed: () => success
              ? context.goNamed('curriculum', pathParameters: {'id': courseId})
              : context.goNamed('checkout', pathParameters: {'id': courseId})),
      if (!success)
        AppButton(
            label: 'mvp.back_to_courses'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.go(AppRoutes.home)),
    ]);
  }
}
