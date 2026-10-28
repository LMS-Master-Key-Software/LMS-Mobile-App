import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/medical_course.dart';
import '../../domain/repositories/course_repository.dart';

sealed class CourseEvent {
  const CourseEvent();
}

enum CoursePriceFilter { all, free, paid }

final class CoursePriceChanged extends CourseEvent {
  const CoursePriceChanged(this.priceFilter);
  final CoursePriceFilter priceFilter;
}

final class CourseRatingChanged extends CourseEvent {
  const CourseRatingChanged(this.highRatedOnly);
  final bool highRatedOnly;
}

final class CourseSearchChanged extends CourseEvent {
  const CourseSearchChanged(this.query);
  final String query;
}

final class CourseCategoryChanged extends CourseEvent {
  const CourseCategoryChanged(this.category);
  final String category;
}

final class CourseSavedToggled extends CourseEvent {
  const CourseSavedToggled(this.id);
  final String id;
}

final class CourseTabChanged extends CourseEvent {
  const CourseTabChanged(this.index);
  final int index;
}

final class CourseSessionReset extends CourseEvent {
  const CourseSessionReset();
}

class CourseState {
  const CourseState({
    required this.courses,
    this.query = '',
    this.category = 'All',
    this.savedIds = const {},
    this.tabIndex = 0,
    this.priceFilter = CoursePriceFilter.all,
    this.highRatedOnly = false,
  });

  final List<MedicalCourse> courses;
  final String query;
  final String category;
  final Set<String> savedIds;
  final int tabIndex;
  final CoursePriceFilter priceFilter;
  final bool highRatedOnly;

  List<MedicalCourse> get filtered => courses.where((course) {
        final matchesCategory =
            category == 'All' || course.category == category;
        final matchesPrice = switch (priceFilter) {
          CoursePriceFilter.all => true,
          CoursePriceFilter.free => course.isFree,
          CoursePriceFilter.paid => !course.isFree,
        };
        final matchesRating = !highRatedOnly || course.rating >= 4.8;
        final needle = query.trim().toLowerCase();
        final matchesQuery = needle.isEmpty ||
            course.title.toLowerCase().contains(needle) ||
            course.instructor.toLowerCase().contains(needle) ||
            course.category.toLowerCase().contains(needle);
        return matchesCategory && matchesQuery && matchesPrice && matchesRating;
      }).toList();

  List<MedicalCourse> get saved =>
      courses.where((course) => savedIds.contains(course.id)).toList();

  CourseState copyWith({
    String? query,
    String? category,
    Set<String>? savedIds,
    int? tabIndex,
    CoursePriceFilter? priceFilter,
    bool? highRatedOnly,
  }) =>
      CourseState(
        courses: courses,
        query: query ?? this.query,
        category: category ?? this.category,
        savedIds: savedIds ?? this.savedIds,
        tabIndex: tabIndex ?? this.tabIndex,
        priceFilter: priceFilter ?? this.priceFilter,
        highRatedOnly: highRatedOnly ?? this.highRatedOnly,
      );
}

class CourseBloc extends Bloc<CourseEvent, CourseState> {
  CourseBloc(CourseRepository repository)
      : super(CourseState(courses: repository.courses)) {
    on<CourseSearchChanged>(
        (event, emit) => emit(state.copyWith(query: event.query)));
    on<CourseCategoryChanged>(
        (event, emit) => emit(state.copyWith(category: event.category)));
    on<CourseSavedToggled>((event, emit) {
      final ids = {...state.savedIds};
      if (!ids.add(event.id)) ids.remove(event.id);
      emit(state.copyWith(savedIds: ids));
    });
    on<CourseTabChanged>(
        (event, emit) => emit(state.copyWith(tabIndex: event.index)));
    on<CoursePriceChanged>(
        (event, emit) => emit(state.copyWith(priceFilter: event.priceFilter)));
    on<CourseRatingChanged>((event, emit) =>
        emit(state.copyWith(highRatedOnly: event.highRatedOnly)));
    on<CourseSessionReset>(
        (event, emit) => emit(CourseState(courses: state.courses)));
  }
}
