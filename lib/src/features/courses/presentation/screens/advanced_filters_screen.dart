import 'package:cources/src/imports/imports.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/course_bloc.dart';

class AdvancedFiltersScreen extends StatelessWidget {
  const AdvancedFiltersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CourseBloc>().state;
    return MedicalScreen(
        title: 'mvp.advanced_filters'.tr(),
        bottom: AppButton(
            label: 'mvp.show_results'.tr(),
            isFullWidth: true,
            onPressed: () => context.pop()),
        children: [
          MedicalHeading('mvp.specialty'.tr()),
          Wrap(spacing: AppSpacing.sm, children: [
            for (final category in [
              'All',
              'Anatomy',
              'Cardiology',
              'Pharmacology'
            ])
              ChoiceChip(
                  label:
                      Text(category == 'All' ? 'medical.all'.tr() : category),
                  selected: state.category == category,
                  onSelected: (_) => context
                      .read<CourseBloc>()
                      .add(CourseCategoryChanged(category)))
          ]),
          MedicalHeading('mvp.price'.tr()),
          Wrap(spacing: AppSpacing.sm, children: [
            for (final choice in CoursePriceFilter.values)
              ChoiceChip(
                  label: Text('mvp.price_${choice.name}'.tr()),
                  selected: state.priceFilter == choice,
                  onSelected: (_) => context
                      .read<CourseBloc>()
                      .add(CoursePriceChanged(choice)))
          ]),
          MedicalPanel(
              child: SwitchListTile(
                  title: Text('mvp.high_rated'.tr()),
                  value: state.highRatedOnly,
                  onChanged: (value) => context
                      .read<CourseBloc>()
                      .add(CourseRatingChanged(value)))),
          AppButton(
              label: 'mvp.reset_filters'.tr(),
              variant: ButtonVariant.outline,
              isFullWidth: true,
              onPressed: () {
                final bloc = context.read<CourseBloc>();
                bloc.add(const CourseCategoryChanged('All'));
                bloc.add(const CoursePriceChanged(CoursePriceFilter.all));
                bloc.add(const CourseRatingChanged(false));
              }),
        ]);
  }
}
