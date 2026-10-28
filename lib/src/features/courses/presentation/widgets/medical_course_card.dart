import 'package:cources/src/imports/imports.dart';
import '../../domain/entities/medical_course.dart';
import '../bloc/course_bloc.dart';
import '../../../study/presentation/bloc/study_cubit.dart';

class MedicalCourseCard extends StatelessWidget {
  const MedicalCourseCard(
      {super.key, required this.course, this.compact = false});
  final MedicalCourse course;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final saved = context
        .select((CourseBloc bloc) => bloc.state.savedIds.contains(course.id));
    return InkWell(
      borderRadius: AppBorders.card,
      onTap: () {
        context.read<StudyCubit>().viewCourse(course.id);
        context.pushNamed('courseDetail', pathParameters: {'id': course.id});
      },
      child: Container(
        padding: EdgeInsets.all(AppSpacing.cardPadding),
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: AppBorders.card,
            boxShadow: AppShadows.card),
        child: Row(children: [
          ClipRRect(
              borderRadius: AppBorders.sm,
              child: Image.asset(course.imageAsset,
                  width: AppSpacing.xxxl,
                  height: AppSpacing.xxxl,
                  fit: BoxFit.cover)),
          SizedBox(width: AppSpacing.md),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(course.category,
                    style: context.textTheme.labelSmall
                        ?.copyWith(color: context.colors.primary)),
                SizedBox(height: AppSpacing.xs),
                Text(course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                SizedBox(height: AppSpacing.xs),
                Text(course.instructor,
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant)),
                Text(course.isFree ? 'mvp.free'.tr() : '\$${course.price} DEMO',
                    style: context.textTheme.labelMedium?.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w700)),
                SizedBox(height: AppSpacing.sm),
                Row(children: [
                  Icon(Icons.star_rounded,
                      size: AppSpacing.md, color: context.colors.secondary),
                  Expanded(
                    child: Text(' ${course.rating}  •  ${course.duration}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall),
                  )
                ]),
              ])),
          IconButton(
            tooltip: saved ? 'medical.remove_saved'.tr() : 'medical.save'.tr(),
            onPressed: () =>
                context.read<CourseBloc>().add(CourseSavedToggled(course.id)),
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border,
                color: context.colors.primary),
          ),
        ]),
      ),
    );
  }
}
